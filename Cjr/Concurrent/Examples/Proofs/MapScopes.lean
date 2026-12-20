import Cjr.Concurrent.Examples.Proofs.ConcurrentHashMap
import Cjr.LinkedList.Heap

namespace Cjr.Concurrent.Examples.ConcurrentHashMap
open Exceptions (Control Frame Completion)

/-- The head, count and bucket snapshot are fields 1 and 2. A closure or a
child thread must establish its own scope even when created inside a lock. -/
def mutableField (i : Nat) : Bool := i == 1 || i == 2

section
variable {writes : Bool}

mutual
def checkExpr (writes : Bool) (inside : Bool) : Expr → Bool
  | .val v => safeValue writes v
  | .var _ | .mutexNew => true
  | .recE _ _ b | .spawn b => checkExpr writes false b
  | .letE _ a b | .app a b | .seq a b | .whileE a b | .binOp _ a b |
    .offset a b => checkExpr writes inside a && checkExpr writes inside b
  | .ifE a b c => checkExpr writes inside a && checkExpr writes inside b && checkExpr writes inside c
  | .store a b => checkExpr writes inside a && checkExpr writes inside b && writes
  | .alloc a => checkExpr writes inside a && writes
  | .load a | .structLoad a _ | .get a => checkExpr writes inside a
  | .fieldLoad a i => checkExpr writes inside a && (!mutableField i || inside)
  | .fieldStore a i b => checkExpr writes inside a && checkExpr writes inside b && mutableField i && inside && writes
  | .lockE a (some b) => checkExpr writes inside a && checkExpr writes true b
  | .new vs es => writes && (safeValues writes vs && safeExprs writes inside es)
  | .struct vs es => safeValues writes vs && safeExprs writes inside es
  | _ => false
def safeValue (writes : Bool) : Val → Bool
  | .lit _ => true
  | .recE _ _ body => checkExpr writes false body
  | .struct vs => safeValues writes vs
def safeValues (writes : Bool) : List Val → Bool
  | [] => true
  | v :: vs => safeValue writes v && safeValues writes vs
def safeExprs (writes : Bool) (inside : Bool) : List Expr → Bool
  | [] => true
  | e :: es => checkExpr writes inside e && safeExprs writes inside es
end

private theorem weaken (h : checkExpr writes false e) (b : Bool) : checkExpr writes b e := by
  cases b with
  | false => exact h
  | true =>
    induction e using Expr.rec
      (motive_1 := fun _ => True) (motive_3 := fun _ => True)
      (motive_4 := fun _ => True)
      (motive_5 := fun es => safeExprs writes false es → safeExprs writes true es)
      (motive_6 := fun _ => True) (motive_7 := fun _ => True) <;>
      simp_all [checkExpr, safeExprs]
    case lockE _ body _ => cases body <;> simp_all [checkExpr]
    all_goals grind

private theorem substExpr (he : checkExpr writes g e) (hv : safeValue writes v) :
    checkExpr writes g (substitute x (.immutable v) e) := by
  suffices ∀ b, checkExpr writes b e → checkExpr writes b (substitute x (.immutable v) e) from this g he
  clear he
  apply Expr.rec (t := e)
    (motive_2 := fun e => ∀ g, checkExpr writes g e → checkExpr writes g (substitute x (.immutable v) e))
    (motive_1 := fun u => safeValue writes u → safeValue writes (substituteVal x (.immutable v) u))
    (motive_3 := fun _ => True)
    (motive_4 := fun vs => safeValues writes vs → safeValues writes (substituteVals x (.immutable v) vs))
    (motive_5 := fun es => ∀ b, safeExprs writes b es → safeExprs writes b (substituteExprs x (.immutable v) es))
    (motive_6 := fun _ => True)
    (motive_7 := fun body => ∀ b, body = some b → checkExpr writes true b →
        checkExpr writes true (substitute x (.immutable v) b)) <;>
    intros <;>
    try simp only [substitute, substituteVal, substituteVals, substituteExprs, checkExpr,
      safeValue, safeValues, safeExprs, Bool.and_eq_true_iff, Bool.false_eq_true] at *
  case lockE =>
    rename_i receiver body hrec hbody g he
    cases body <;> simp only [substituteCleanup,checkExpr,Bool.and_eq_true_iff,Bool.false_eq_true] at *
    exact ⟨hrec _ he.1, hbody _ rfl he.2⟩
  all_goals try split
  all_goals first | trivial | grind

private theorem binder (he : checkExpr writes g e) (hv : safeValue writes v) :
    checkExpr writes g (substBinder b v e) := by
  cases b with
  | none => exact he
  | some => exact substExpr he hv

private def ctx (writes : Bool) (g : Bool) (k : CtxItem) := checkExpr writes g (fillItem k unitExpr)
private theorem plug (k : CtxItem) (e : Expr) :
    checkExpr writes g (fillItem k e) = (ctx writes g k && checkExpr writes g e) := by
  cases k <;> simp [ctx,fillItem,unitExpr,checkExpr,safeExprs,safeValue,
    Bool.and_assoc,Bool.and_comm,Bool.and_left_comm]
  rename_i body
  cases body <;> simp [checkExpr,safeValue]

private theorem split_scope (he : checkExpr writes g e) (parts : decompose e = (ks,r)) :
    checkExpr writes g r ∧ ∀ k ∈ ks, ctx writes g k = true := by
  have eq := decompose_fill e
  rw [parts] at eq
  change fill ks r = e at eq
  rw [← eq] at he
  clear eq parts e
  induction ks with
  | nil => exact ⟨he,by simp⟩
  | cons k rest ih =>
    change checkExpr writes g (fillItem k (fill rest r)) = true at he
    rw [plug,Bool.and_eq_true_iff] at he
    obtain ⟨hr,hrest⟩ := ih he.2
    exact ⟨hr,by simpa using And.intro he.1 hrest⟩

private theorem append_ok (xs ys : List Val) :
    safeValues writes (xs ++ ys) = (safeValues writes xs && safeValues writes ys) := by
  induction xs with
  | nil => simp [safeValues]
  | cons a xs ih => simp [safeValues, ih, Bool.and_assoc]

private theorem get_ok {i : Nat} (ok : safeValues writes vs) (found : vs[i]? = some v) : safeValue writes v := by
  induction vs generalizing i with
  | nil => simp at found
  | cons x xs ih =>
    cases i with
    | zero => simp at found; subst v; exact (Bool.and_eq_true_iff.mp ok).1
    | succ i => exact ih (Bool.and_eq_true_iff.mp ok).2 (by simpa using found)

private theorem bin_ok (h : binOpEval op v u = some r) : safeValue writes r := by
  unfold binOpEval at h
  split at h
  · obtain ⟨_, _, h⟩ := Option.bind_eq_some_iff.mp h
    obtain ⟨_, _, h⟩ := Option.bind_eq_some_iff.mp h
    cases h; rfl
  all_goals try split at h
  all_goals first | contradiction | (cases h; rfl) | (cases op <;> cases h <;> rfl)

private def Clean (writes : Bool) {K : Type} (xs : FMap K Val) := ∀ p ∈ xs, safeValue writes p.2 = true

private theorem Clean.get [DecidableEq K] {xs : FMap K Val} (h : Clean writes xs)
    (hit : xs.lookup k = some v) : safeValue writes v := by
  induction xs with
  | nil => contradiction
  | cons a xs ih =>
    simp only [FMap.lookup] at hit
    split at hit
    · cases hit; exact h a (.head _)
    · exact ih (fun p m => h p (.tail _ m)) hit

private theorem Clean.put [DecidableEq K] {xs : FMap K Val} (h : Clean writes xs) (good : safeValue writes v) :
    Clean writes (xs.insert k v) := by
  intro p hit
  rcases List.mem_cons.mp hit with rfl | tail
  · exact good
  · exact h p (List.mem_filter.mp tail).1

private theorem Clean.merge [DecidableEq K] {xs ys : FMap K Val}
    (a : Clean writes xs) (b : Clean writes ys) : Clean writes (xs.union ys) := by
  induction xs with
  | nil => exact b
  | cons p xs ih => exact (ih (fun q m => a q (.tail _ m))).put (a p (.head _))

private theorem cells_ok (l n) : Clean writes (initCells l n) := by
  induction n with
  | zero => exact fun _ h => nomatch h
  | succ n ih => exact ih.put rfl

private theorem fields_ok (l i) (good : safeValues writes vs) : Clean writes (initFields l vs i) := by
  induction vs generalizing i with
  | nil => exact fun _ h => nomatch h
  | cons v vs ih =>
    obtain ⟨hv,hs⟩ := Bool.and_eq_true_iff.mp good
    exact (ih _ hs).put hv

private def MemoryOK (writes : Bool) (s : State) := Clean writes s.raw ∧ Clean writes s.obj

local macro "operand " arg:term " at " step:ident : tactic =>
  `(tactic| cases ($arg) <;> try (change none = some _ at $(⟨step.raw⟩); contradiction))

local macro "result_of " step:ident : tactic =>
  `(tactic| (change some (_,_) = some (_,_) at $(⟨step.raw⟩); injection $step with pair; cases pair))

/-- An immutable field can change only when its object is first allocated.
This applies in particular to the mutex in field zero. -/
structure Stable (s z : State) : Prop where
  le : s.next ≤ z.next
  keep : ∀ o i, mutableField i = false → o < s.next ∨ z.next ≤ o →
    z.obj.lookup (⟨o⟩,i) = s.obj.lookup (⟨o⟩,i)

theorem Stable.refl (s : State) : Stable s s := ⟨le_rfl, fun _ _ _ _ => rfl⟩

theorem Stable.trans (a : Stable s z) (b : Stable z r) : Stable s r := by
  have l := a.le
  have m := b.le
  refine ⟨le_trans l m,?_⟩
  intro o i fixed bounds
  rw [b.keep o i fixed (by omega),a.keep o i fixed (by omega)]

private theorem Stable.newObj (s : State) (vs : List Val) :
    Stable s {s with next := s.next + 1, obj := (initFields s.next vs 0).union s.obj} := by
  constructor
  · simp
  · intro o i _ outside
    change o < s.next ∨ s.next + 1 ≤ o at outside
    have other : o ≠ s.next := by omega
    simp only [FMap.lookup_union,LinkedList.initFields_other _ _ _ _ _ other]

set_option maxHeartbeats 2000000 in
private theorem head_ok (h : baseStep e s = some (r,z)) (he : checkExpr writes g e) (hs : MemoryOK writes s) :
    checkExpr writes g r ∧ MemoryOK writes z ∧ Stable s z := by
  cases e <;> (try simp only [checkExpr,Bool.and_eq_true_iff,Bool.false_eq_true] at he)
  all_goals try {change none = some _ at h; contradiction}
  case recE => result_of h; exact ⟨he, hs,.refl _⟩
  case app f a =>
    operand f at h; rename_i v; operand v at h
    rename_i f x body; operand a at h; result_of h
    refine ⟨weaken ?_ _, hs,.refl _⟩
    unfold applyRecBody
    apply binder _ he.2
    split
    · exact he.1
    · exact binder he.1 he.1
  case letE x a b =>
    operand a at h; result_of h; exact ⟨binder he.2 he.1, hs,.refl _⟩
  case ifE c a b =>
    operand c at h; rename_i v; operand v at h; rename_i l; operand l at h; rename_i flag
    cases flag <;> result_of h <;> first | exact ⟨he.1.2, hs,.refl _⟩ | exact ⟨he.2, hs,.refl _⟩
  case whileE a b =>
    result_of h; exact ⟨by simp [checkExpr,unitExpr,safeValue,he], hs,.refl _⟩
  case seq a b => operand a at h; result_of h; exact ⟨he.2, hs,.refl _⟩
  case binOp op a b =>
    operand a at h; rename_i v; operand b at h; rename_i u
    change (binOpEval op v u >>= fun v => some (Expr.val v,s)) = _ at h
    obtain ⟨_,hv,h⟩ := Option.bind_eq_some_iff.mp h
    cases h; exact ⟨bin_ok hv, hs,.refl _⟩
  case struct vs es =>
    cases es with
    | nil => result_of h; exact ⟨he.1, hs,.refl _⟩
    | cons a as => operand a at h; result_of h
                   exact ⟨by simp_all [checkExpr,safeExprs,safeValues,append_ok], hs,.refl _⟩
  case structLoad a i =>
    operand a at h; rename_i v; operand v at h; rename_i vs
    change (vs[i]? >>= fun v => some (Expr.val v,s)) = _ at h
    obtain ⟨_,hv,h⟩ := Option.bind_eq_some_iff.mp h
    cases h; exact ⟨get_ok he hv, hs,.refl _⟩
  case new vs es =>
    cases es with
    | nil => result_of h; exact ⟨rfl,⟨hs.1,(fields_ok _ _ he.2.1).merge hs.2⟩,.newObj _ _⟩
    | cons a as => operand a at h; result_of h
                   obtain ⟨rfl,he⟩ := he
                   exact ⟨by simp_all [checkExpr,safeExprs,safeValues,append_ok], hs,.refl _⟩
  case alloc a =>
    operand a at h; rename_i v; operand v at h; rename_i l; operand l at h
    simp only [baseStep] at h
    split at h
    · cases h; exact ⟨rfl, ⟨(cells_ok _ _).merge hs.1, hs.2⟩,by constructor <;> simp_all; omega⟩
    · contradiction
  case offset a b =>
    operand a at h; rename_i v; operand v at h; rename_i l; operand l at h
    operand b at h; rename_i u; operand u at h; rename_i j; operand j at h
    result_of h; exact ⟨rfl, hs,.refl _⟩
  case load a =>
    operand a at h; rename_i v; operand v at h; rename_i l; operand l at h
    simp only [baseStep] at h
    obtain ⟨_,hv,h⟩ := Option.bind_eq_some_iff.mp h
    cases h; exact ⟨hs.1.get hv, hs,.refl _⟩
  case fieldLoad a i =>
    operand a at h; rename_i v; operand v at h; rename_i l; operand l at h
    simp only [baseStep] at h
    obtain ⟨_,hv,h⟩ := Option.bind_eq_some_iff.mp h
    cases h; exact ⟨hs.2.get hv, hs,.refl _⟩
  case store a b =>
    operand a at h; rename_i v; operand v at h; rename_i l; operand l at h
    operand b at h
    simp only [baseStep] at h
    obtain ⟨_,_,h⟩ := Option.bind_eq_some_iff.mp h
    cases h; exact ⟨rfl,⟨hs.1.put he.1.2,hs.2⟩,le_rfl,fun _ _ _ _ => rfl⟩
  case fieldStore a i b =>
    operand a at h; rename_i v; operand v at h; rename_i l; operand l at h
    operand b at h
    simp only [baseStep] at h
    obtain ⟨_,_,h⟩ := Option.bind_eq_some_iff.mp h
    cases h
    refine ⟨rfl,⟨hs.1,hs.2.put he.1.1.1.2⟩,le_rfl,?_⟩
    intro o j fixed _
    apply lookup_insert_other
    intro eq
    have indices : j = i := congrArg Prod.snd eq
    rw [indices,he.1.1.2] at fixed
    contradiction

private def unlock (m : MutexId) : Expr := .unlockE (.val (.lit (.mutex m)))

private inductive Stack (writes : Bool) : List Frame → List MutexId → Prop where
  | nil : Stack writes [] []
  | ordinary (rest : Stack writes fs ms) (ok : ctx writes (!ms.isEmpty) k) : Stack writes (.ordinary k :: fs) ms
  | lock (rest : Stack writes fs ms) : Stack writes (.ensure (some (unlock m)) :: fs) (m :: ms)
  | cleanup (rest : Stack writes fs ms) (ok : safeValue writes v) :
      Stack writes (.finally (.returned v) :: fs) ms

private theorem Stack.push {ks : List CtxItem} (s : Stack writes fs ms) (all : ∀ k ∈ ks, ctx writes (!ms.isEmpty) k = true) :
    Stack writes ((ks.map Frame.ordinary).reverse ++ fs) ms := by
  induction ks generalizing fs with
  | nil => exact s
  | cons k ks ih =>
    simp only [List.map_cons, List.reverse_cons, List.append_assoc, List.singleton_append]
    exact ih (.ordinary s (all k (.head _))) (fun a h => all a (.tail _ h))

private inductive Local (writes : Bool) : Control → List Frame → List MutexId → Prop where
  | eval (s : Stack writes fs ms) (he : checkExpr writes (!ms.isEmpty) e) : Local writes (.eval e) fs ms
  | done (s : Stack writes fs ms) (good : safeValue writes v) : Local writes (.complete (.returned v)) fs ms
  | release (s : Stack writes fs ms) (good : safeValue writes v) :
      Local writes (.eval (unlock m)) (.finally (.returned v) :: fs) (m :: ms)

private theorem local_step {s : State} (ok : Local writes ctrl fs ms) (heap : MemoryOK writes s)
    (move : Exceptions.Step ⟨ctrl, fs, s⟩ d) :
    Local writes d.control d.frames ms ∧ MemoryOK writes d.state ∧ Stable s d.state := by
  cases move <;> cases ok <;> try contradiction
  case value.eval clean stack => exact ⟨.done stack clean, heap,.refl _⟩
  case core.eval head clean stack =>
    obtain ⟨result, next⟩ := head_ok head clean heap
    exact ⟨.eval stack result, next⟩
  case decompose.eval parts clean stack =>
    obtain ⟨r, all⟩ := split_scope clean parts
    have pushed := stack.push all
    simp only [List.map_cons, List.reverse_cons, List.append_assoc, List.singleton_append] at pushed
    exact ⟨.eval pushed r, heap,.refl _⟩
  case decompose.release parts => simp [unlock, decompose] at parts
  case resume.done good stack =>
    cases stack with
    | ordinary rest ok =>
      refine ⟨.eval rest ?_, heap,.refl _⟩
      rw [plug]
      exact Bool.and_eq_true_iff.mpr ⟨ok, good⟩
  case ensure.done good stack =>
    cases stack with
    | lock rest => exact ⟨.release rest good, heap,.refl _⟩
  case finallyReturn.done _ stack =>
    cases stack with
    | cleanup rest ok => exact ⟨.done rest ok, heap,.refl _⟩

local instance : LawfulBEq MutexId where
  eq_of_beq := by rintro ⟨a⟩ ⟨b⟩ h; exact congrArg MutexId.mk (of_decide_eq_true h)
  rfl := by rintro ⟨a⟩; exact decide_eq_true (rfl : a = a)

private def Owns (w : World) (tid : ThreadId) (ms : List MutexId) :=
  ∀ m ∈ ms, ∃ d, w.mutexes.lookup m = some (.held tid d) ∧ ms.count m ≤ d + 1

private theorem Owns.push (owned : Owns w tid ms) (found : w.mutexes.lookup m = some lock)
    (ok : lock.acquire tid = some newLock) :
    Owns (acquireWorld w tid t m body newLock) tid (m :: ms) := by
  intro key mem
  by_cases eq : key = m
  · subst key
    simp only [acquireWorld, putThread, FMap.lookup_insert]
    by_cases prev : m ∈ ms
    · obtain ⟨d, old, bound⟩ := owned _ prev
      rw [old] at found
      cases found
      simp [Mutex.acquire] at ok
      subst newLock
      exact ⟨d+1,rfl,by simpa using bound⟩
    · cases lock with
      | unlocked => cases ok; exact ⟨0,rfl,by simp [List.count_eq_zero_of_not_mem prev]⟩
      | held owner depth =>
        simp [Mutex.acquire] at ok
        obtain ⟨rfl,rfl⟩ := ok
        exact ⟨depth+1,rfl,by simp [List.count_eq_zero_of_not_mem prev]⟩
  · obtain ⟨d,old,bound⟩ := owned key ((List.mem_cons.mp mem).resolve_left eq)
    exact ⟨d,(lookup_insert_other _ _ _ _ eq).trans old,by simpa [Ne.symm eq] using bound⟩

private theorem Owns.pop (owned : Owns w tid (m :: ms)) (found : w.mutexes.lookup m = some lock)
    (ok : lock.release tid = .ok nextLock) :
    Owns (releaseWorld w tid t m nextLock) tid ms := by
  intro key mem
  obtain ⟨d,old,bound⟩ := owned key (.tail _ mem)
  by_cases eq : key = m
  · subst key
    rw [old] at found
    cases found
    simp only [List.count_cons_self] at bound
    have positive := List.count_pos_iff.mpr mem
    cases d with
    | zero => omega
    | succ d =>
      simp [Mutex.release] at ok
      subst nextLock
      exact ⟨d, FMap.lookup_insert _ _ _, by omega⟩
  · exact ⟨d,(lookup_insert_other _ _ _ _ eq).trans old, by simpa [Ne.symm eq] using bound⟩

private def ThreadOK (writes : Bool) (w : World) (tid : ThreadId) (t : Thread) : Prop :=
  ∃ ms, Local writes t.control t.frames ms ∧ Owns w tid ms

private def ResultOK (writes : Bool) : Completion → Prop
  | .returned v => safeValue writes v
  | .raised _ => False

private def FutureOK (writes : Bool) (w : World) :=
  ∀ fid owner r, w.futures.lookup fid = some ⟨owner, some r⟩ → ResultOK writes r

structure WorldOK (writes : Bool) (w : World) : Prop where
  heap : MemoryOK writes w.state
  future : FutureOK writes w
  thread : ∀ tid t, w.threads.lookup tid = some t → ThreadOK writes w tid t

private theorem ThreadOK.observe (ok : ThreadOK writes w tid t) (valid : ResultOK writes r) :
    ThreadOK writes w tid {t with control := .complete r, status := .running} := by
  rcases t with ⟨c,fs,st,status⟩
  obtain ⟨ms, localOk, locks⟩ := ok
  simp only at localOk
  cases r with
  | raised => contradiction
  | returned v =>
    cases localOk with
    | eval frames _ | done frames _ => exact ⟨_, .done frames valid, locks⟩
    | release frames good =>
      refine ⟨_, .done (.cleanup frames good) valid, ?_⟩
      intro m mem
      obtain ⟨d, owns, count⟩ := locks m (.tail _ mem)
      exact ⟨d, owns, by rw [List.count_cons] at count; split at count <;> omega⟩

private theorem ThreadOK.child (w : World) (tid : ThreadId) (ok : checkExpr writes false body) :
    ThreadOK writes w tid {control := .eval body} :=
  ⟨[], .eval .nil ok, fun _ mem => nomatch mem⟩

private theorem go_heap (go : ThreadStep w tid t n) (safe : WorldOK writes w) (ok : ThreadOK writes w tid t) :
    MemoryOK writes n.state ∧ Stable w.state n.state := by
  cases go <;> try exact ⟨safe.heap,.refl _⟩
  case «local» move =>
    obtain ⟨_, ctrl, _⟩ := ok
    obtain ⟨_,heap,stable⟩ := local_step (s := (loadThread w t).state) ctrl safe.heap move
    exact ⟨heap,stable.le,stable.keep⟩

private theorem go_future (go : ThreadStep w tid t n) (safe : WorldOK writes w) (ok : ThreadOK writes w tid t) :
    FutureOK writes n := by
  cases go <;> try exact safe.future
  case spawn =>
    intro fid owner r ready
    by_cases eq : fid = ⟨w.nextThread⟩
    · simp [spawnWorld,eq] at ready
    · exact safe.future fid owner r (by simpa [spawnWorld,lookup_insert_other,eq] using ready)
  case publish ctrl =>
    intro fid owner r ready
    by_cases eq : fid = ⟨tid.id⟩
    · simp [publishWorld,eq] at ready
      obtain ⟨_,rfl⟩ := ready
      obtain ⟨_, localOk, _⟩ := ok
      rename_i result _ control _ _ _
      rw [control] at localOk
      cases localOk with | done _ good => exact good
    · exact safe.future fid owner r (by simpa [publishWorld,lookup_insert_other,eq] using ready)

/-- Updates to other threads cannot reduce the depth of a lock we own. -/
private theorem go_other (go : ThreadStep w tid t n) (safe : WorldOK writes w) (ok : ThreadOK writes w tid t)
    (other : k ≠ tid) (found : n.threads.lookup k = some u) : ThreadOK writes n k u := by
  suffices w.threads.lookup k = some u ∨ ∃ body, u = {control := .eval body} ∧ checkExpr writes false body by
    rcases this with old | ⟨_, rfl, body⟩
    · obtain ⟨ms, ctrl, locks⟩ := safe.thread _ _ old
      refine ⟨ms,ctrl,?_⟩
      intro m mem
      obtain ⟨d, held, bound⟩ := locks m mem
      exact ⟨d,other_thread_preserves_lock go held (Ne.symm other),bound⟩
    · exact .child n k body
  cases go
  case spawn stackfree fresh running control =>
    by_cases child : k = ⟨w.nextThread⟩
    · simp [spawnWorld,child] at found
      obtain ⟨_,localOk,_⟩ := ok
      rw [control] at localOk
      cases localOk with
      | eval _ body => exact .inr ⟨_,found.symm,body⟩
    · exact .inl (by simpa [spawnWorld, lookup_insert_other, child, other] using found)
  all_goals
    left
    simpa [localWorld, blockWorld, waitMutexWorld, putThread, publishWorld, acquireWorld,
      newMutexWorld, releaseWorld, observeWorld, illegalUnlockWorld, lookup_insert_other, other] using found

private theorem go_self (go : ThreadStep w tid t n) (safe : WorldOK writes w) (ok : ThreadOK writes w tid t)
    (before : w.threads.lookup tid = some t) (found : n.threads.lookup tid = some u) : ThreadOK writes n tid u := by
  have observed := fun {r : Completion} (v : ResultOK writes r) => ok.observe v
  obtain ⟨ms, localOk, locks⟩ := ok
  cases go
  case spawn stackfree fresh running control =>
    have ne : tid ≠ ⟨w.nextThread⟩ := by
      intro eq
      rw [eq] at before
      simp [Concurrent.fresh,before] at fresh
    simp [spawnWorld,lookup_insert_other,ne] at found
    subst u
    exact observed (r := .returned (.lit (.future ⟨w.nextThread⟩))) rfl
  all_goals
    simp only [localWorld, blockWorld, waitMutexWorld, putThread, publishWorld, acquireWorld,
      newMutexWorld, releaseWorld, observeWorld, illegalUnlockWorld, FMap.lookup_insert,Option.some.injEq] at found
    subst u
  case «local» _ move => exact ⟨ms, (local_step (s := (loadThread w t).state) localOk safe.heap move).1, locks⟩
  case newMutex unused running ctrl =>
    rw [ctrl] at localOk
    cases localOk with
    | eval stack _ =>
      refine ⟨ms, .done stack rfl, ?_⟩
      intro m mem
      obtain ⟨d, held, count⟩ := locks m mem
      have other : m ≠ ⟨w.nextMutex⟩ := by rintro rfl; rw [unused] at held; contradiction
      exact ⟨d, (lookup_insert_other _ _ _ _ other).trans held, count⟩
  case lock body lookup success running ctrl =>
    rw [ctrl] at localOk
    cases localOk with
    | eval stack he =>
      cases body <;> simp only [checkExpr,Bool.and_eq_true_iff,Bool.false_eq_true] at he
      exact ⟨_, .eval (.lock stack) he.2, locks.push lookup success⟩
  case unlock lookup success running ctrl =>
    rw [ctrl] at localOk
    generalize ef : t.frames = fs at localOk ⊢
    cases localOk with
    | eval _ he => contradiction
    | release stack good =>
      exact ⟨_, .done (.cleanup stack good) rfl, locks.pop lookup success⟩
  case illegalUnlock lookup fail running ctrl =>
    rw [ctrl] at localOk
    generalize ef : t.frames = fs at localOk
    cases localOk with
    | eval _ he => contradiction
    | release stack good =>
      obtain ⟨d,held,_⟩ := locks _ (.head _)
      rw [held] at lookup
      cases lookup
      cases d <;> simp [Mutex.release] at fail
  case get ready _ _ | wake ready _ => exact observed (safe.future _ _ _ ready)
  all_goals exact ⟨ms, localOk, locks⟩

theorem WorldOK.preserve (safe : WorldOK writes w) (before : w.threads.lookup tid = some t)
    (go : ThreadStep w tid t n) : WorldOK writes n := by
  have old := safe.thread tid t before
  refine ⟨(go_heap go safe old).1, go_future go safe old, ?_⟩
  intro k u found
  by_cases same : k = tid
  · subst k
    exact go_self go safe old before found
  · exact go_other go safe old same found

theorem WorldOK.stable (good : WorldOK writes w) (thread : w.threads.lookup tid = some t)
    (go : step tid w = some u) : Stable w.state u.state := by
  unfold step at go
  split at go
  · contradiction
  rw [thread] at go
  exact (go_heap (advance_sound go) good (good.thread _ _ thread)).2

theorem WorldOK.follow (good : WorldOK writes w) (pre : MachinePrefix w h u tr) :
    WorldOK writes u ∧ Stable w.state u.state := by
  induction pre with
  | start => exact ⟨good,.refl _⟩
  | append _ found _ go ih =>
    refine ⟨?_, ih.2.trans (ih.1.stable found go)⟩
    unfold step at go
    split at go
    · contradiction
    rw [found] at go
    exact ih.1.preserve found (advance_sound go)

theorem initial_ok (checked : checkExpr writes false program) :
    WorldOK writes (start program Exceptions.Examples.initial) := by
  constructor
  · exact ⟨(fun _ mem => nomatch mem), fun _ mem => nomatch mem⟩
  · intro _ _ _ found
    contradiction
  · intro tid t found
    simp [start, FMap.lookup] at found
    obtain ⟨_, rfl⟩ := found
    exact .child _ _ checked

theorem world_ok (checked : checkExpr writes false program)
    (pre : MachinePrefix (start program Exceptions.Examples.initial) [] w h) : WorldOK writes w :=
  ((initial_ok checked).follow pre).1

/-- Innermost scoped lock, skipping expression evaluation and completed cleanups. -/
def scope : List Frame → Option MutexId
  | [] => none
  | .ensure (some (.unlockE (.val (.lit (.mutex m))))) :: _ => some m
  | _ :: fs => scope fs

private theorem Stack.top (ok : Stack writes fs ms) : scope fs = ms.head? := by
  induction ok with
  | nil | lock => rfl
  | ordinary _ _ ih | cleanup _ _ ih => exact ih

/-- The concrete load and store redexes for the table pointer, count, and bucket
snapshot. A field initialization is a separate publication obligation. -/
inductive FieldAccess (o : Loc) (i : Nat) : Control → Prop where
  | read : FieldAccess o i (.eval (.fieldLoad (.val (.lit (.obj o))) i))
  | write : FieldAccess o i (.eval (.fieldStore (.val (.lit (.obj o))) i (.val v)))

end

abbrev scopedAccess := checkExpr true
abbrev readOnly := checkExpr false false


open Race

theorem WorldOK.live (ok : WorldOK writes w)
    (thread : w.threads.lookup tid = some t) (ev : eventFor w tid t i = some e) :
    ∀ base, e.action ≠ .freeRaw base := by
  obtain ⟨_,ctrl,_⟩ := ok.thread _ _ thread
  intro base eq
  unfold eventFor at ev
  repeat' split at ev
  all_goals try contradiction
  all_goals try (cases ev; contradiction)
  all_goals try (rename_i he; rw [he] at ctrl; cases ctrl; contradiction)
  all_goals simp_all [Option.bind_eq_some_iff,observedAction]
  all_goals grind [observedAction]

private theorem no_write (code : checkExpr false g expr)
    (used : a ∈ accesses tid s expr) : a.kind = .read := by
  unfold accesses at used
  split at used <;> simp_all [checkExpr]

private theorem WorldOK.source (ok : WorldOK writes w) (thread : w.threads.lookup tid = some t)
    (ev : eventFor w tid t i = some e) (used : a ∈ e.accesses) :
    ∃ g expr, checkExpr writes g expr ∧ a ∈ accesses tid w.state expr := by
  obtain ⟨ms,ctrl,_⟩ := ok.thread _ _ thread
  refine ⟨!ms.isEmpty,?_⟩
  unfold eventFor at ev
  repeat' split at ev
  all_goals try contradiction
  all_goals try (cases ev; contradiction)
  all_goals try (rename_i he; rw [he] at ctrl; cases ctrl; contradiction)
  all_goals simp_all [Option.bind_eq_some_iff]
  all_goals try (obtain ⟨_,_,_,_,rfl⟩ := ev; contradiction)
  obtain ⟨_,rfl⟩ := ev
  generalize h : t.frames = fs at ctrl
  cases ctrl
  all_goals try contradiction
  rename_i code _
  exact ⟨_,code,used⟩

theorem WorldOK.read (ok : WorldOK false w) (thread : w.threads.lookup tid = some t)
    (ev : eventFor w tid t i = some e) (used : a ∈ e.accesses) : a.kind = .read := by
  obtain ⟨_,_,code,access⟩ := ok.source thread ev used
  exact no_write code access

theorem WorldOK.immutable (ok : WorldOK writes w) (thread : w.threads.lookup tid = some t)
    (ev : eventFor w tid t k = some e) (used : a ∈ e.accesses)
    (cell : a.cell = .object ⟨o⟩ i) (fixed : mutableField i = false)
    (old : a.kind ≠ .initialize) : a.kind = .read := by
  obtain ⟨g,expr,code,access⟩ := ok.source thread ev used
  unfold accesses at access
  split at access <;> simp_all [checkExpr, rawCells]
  all_goals grind

/-- A cut in a sequential constructor where the remaining term and every
closure reachable from the heap are read-only. -/
def readerReady (w : World) : Bool :=
  match w.threads, w.futures with
  | [(⟨0⟩, ⟨.eval e, [], _, _⟩)], [] =>
    readOnly e && w.state.raw.all (fun x => safeValue false x.2) &&
      w.state.obj.all (fun x => safeValue false x.2)
  | _, _ => false

/-- Only construction runs for a prescribed number of steps. The client
can run forever and can spawn arbitrarily many threads. -/
def prepare : Nat → World → Bool
  | 0, w => readerReady w
  | n+1, w =>
    match w.threads, step ⟨0⟩ w with
    | [(⟨0⟩, _)], some u => prepare n u
    | _, _ => false

theorem readerReady_sound (ready : readerReady w) :
    WorldOK false w ∧ ∀ tid t, w.threads.lookup tid = some t → tid = ⟨0⟩ := by
  unfold readerReady at ready
  split at ready
  · rename_i e stack status threads futures
    simp only [Bool.and_eq_true, List.all_eq_true] at ready
    refine ⟨⟨⟨ready.1.2,ready.2⟩, ?_, ?_⟩, ?_⟩
    · intro _ _ _ found
      rw [futures] at found
      contradiction
    · intro tid t found
      simp [threads,FMap.lookup] at found
      obtain ⟨_,rfl⟩ := found
      exact ⟨[], .eval .nil ready.1.1, fun _ mem => nomatch mem⟩
    · intro tid t found
      simp [threads,FMap.lookup] at found
      exact found.1
  · contradiction

theorem readOnly_scoped (h : readOnly e) : scopedAccess false e := by
  suffices ∀ g, checkExpr false g e → checkExpr true g e from this false h
  clear h
  apply Expr.rec (t := e)
    (motive_1 := fun u => safeValue false u → safeValue true u)
    (motive_2 := fun e => ∀ g, checkExpr false g e → checkExpr true g e)
    (motive_3 := fun _ => True)
    (motive_4 := fun vs => safeValues false vs → safeValues true vs)
    (motive_5 := fun es => ∀ g, safeExprs false g es → safeExprs true g es)
    (motive_6 := fun _ => True)
    (motive_7 := fun opt => ∀ b, opt = some b → checkExpr false true b → checkExpr true true b) <;>
    intros <;> try simp only [checkExpr,safeValue,safeValues,safeExprs,Bool.and_eq_true_iff,Bool.false_eq_true] at *
  case lockE _ body _ _ _ _ => cases body <;> simp only [checkExpr,Bool.and_eq_true_iff] at * <;> grind
  all_goals grind

theorem field_protected (checked : scopedAccess false program)
    (pre : MachinePrefix (start program Exceptions.Examples.initial) [] w h)
    (thread : w.threads.lookup tid = some t) (access : FieldAccess o i t.control)
    (mutable : mutableField i) : ∃ m, scope t.frames = some m ∧ Holds w tid m := by
  obtain ⟨ms, localOk, locks⟩ := (world_ok checked pre).thread _ _ thread
  have guarded : Stack true t.frames ms ∧ !ms.isEmpty = true := by
    generalize ec : t.control = ctrl at localOk access
    cases access <;> cases localOk with
    | eval stack he => exact ⟨stack,by simp [checkExpr, mutable, safeValue] at he ⊢; tauto⟩
  obtain ⟨stack, nonempty⟩ := guarded
  cases ms with
  | nil => contradiction
  | cons m rest =>
    obtain ⟨_, held, _⟩ := locks m (.head _)
    exact ⟨m, stack.top, _, held⟩

theorem newWithKeyOps_scoped (hash equal : Expr) (capacity concurrency : Nat)
    (hh : scopedAccess false hash) (he : scopedAccess false equal) :
    scopedAccess false (newWithKeyOps hash equal capacity concurrency) := by
  change (true && (true && (true && (true && (true && (true &&
    (scopedAccess false hash && (scopedAccess false equal && true)))))))) = true
  rw [hh, he]
  rfl

theorem newMap_scoped (capacity concurrency : Nat) :
    scopedAccess false (newMap capacity concurrency) := rfl

theorem get_scoped (hm : scopedAccess false map) (hk : scopedAccess false key) :
    scopedAccess false (get map key) := by
  change (true && (true && (scopedAccess false map && (scopedAccess false key && true)))) = true
  rw [hm, hk]
  rfl

theorem contains_scoped (hm : scopedAccess false map) (hk : scopedAccess false key) :
    scopedAccess false (contains map key) := get_scoped hm hk

theorem size_scoped (hm : scopedAccess false map) : scopedAccess false (size map) :=
  Bool.and_eq_true_iff.mpr ⟨rfl, hm⟩

theorem isEmpty_scoped (hm : scopedAccess false map) : scopedAccess false (isEmpty map) :=
  Bool.and_eq_true_iff.mpr ⟨size_scoped hm, rfl⟩

theorem iterator_scoped (hm : scopedAccess false map) : scopedAccess false (iterator map) := by
  have inside : scopedAccess true map := weaken hm true
  change (true && (((scopedAccess false map && true) && (scopedAccess true map && true)) && true)) = true
  rw [hm, inside]
  rfl

set_option maxRecDepth 4096
set_option maxHeartbeats 1500000

private theorem arguments_scoped (hm : scopedAccess false map) (hk : scopedAccess false key)
    (hv : scopedAccess false value) : scopedAccess false (.struct [] [map,key,value]) := by
  simp [scopedAccess, checkExpr, safeValues, safeExprs,hm,hk,hv]

theorem add_scoped (hm : scopedAccess false map) (hk : scopedAccess false key)
    (hv : scopedAccess false value) : scopedAccess false (add map key value) :=
  Bool.and_eq_true_iff.mpr ⟨rfl, arguments_scoped hm hk hv⟩

theorem addIfAbsent_scoped (hm : scopedAccess false map) (hk : scopedAccess false key)
    (hv : scopedAccess false value) : scopedAccess false (addIfAbsent map key value) :=
  Bool.and_eq_true_iff.mpr ⟨rfl, arguments_scoped hm hk hv⟩

theorem replace_scoped (hm : scopedAccess false map) (hk : scopedAccess false key)
    (hv : scopedAccess false value) : scopedAccess false (replace map key value) :=
  Bool.and_eq_true_iff.mpr ⟨rfl, arguments_scoped hm hk hv⟩

theorem entryView_scoped (hm : scopedAccess false map) (hk : scopedAccess false key)
    (hv : scopedAccess false value) : scopedAccess false (entryView map key value) :=
  Bool.and_eq_true_iff.mpr ⟨rfl, arguments_scoped hm hk hv⟩

theorem remove_scoped (hm : scopedAccess false map) (hk : scopedAccess false key) :
    scopedAccess false (remove map key) :=
  Bool.and_eq_true_iff.mpr ⟨rfl, arguments_scoped hm hk (value := unitExpr) rfl⟩

end Cjr.Concurrent.Examples.ConcurrentHashMap
