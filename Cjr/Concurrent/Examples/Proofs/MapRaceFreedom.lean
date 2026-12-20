import Cjr.Concurrent.Examples.Proofs.MapScopes

namespace Cjr.Concurrent.Examples.ConcurrentHashMap
open Race
open Exceptions.Examples (initial)

/-- An ordinary transition recording a memory action, with its pre- and
post-states. No checked step or race verdict occurs in this relation. -/
structure AtAccess (program : Expr) (w : World) (h : List Event) (t : Thread)
    (n : World) (e : Event) (a : Access) : Prop where
  past : MachinePrefix (start program initial) [] w h
  thread : w.threads.lookup e.thread = some t
  go : step e.thread w = some n
  event : eventFor w e.thread t h.length = some e
  mem : a ∈ e.accesses

private theorem by_thread (emits : eventFor w tid t i = some e) : e.thread = tid := by
  unfold eventFor at emits
  repeat' split at emits
  all_goals simp_all
  all_goals try simp only [Option.bind_eq_some_iff, Option.some.injEq] at emits
  all_goals grind

private theorem was_recorded (past : MachinePrefix (start program initial) [] w h)
    (seen : p ∈ h) (used : a ∈ p.accesses) :
    ∃ old log t n, AtAccess program old log t n p a ∧ MachinePrefix n (p :: log) w h := by
  induction past with
  | start => contradiction
  | @append first log tid t next prev thread valid go ih =>
    by_cases prior : p ∈ log
    · obtain ⟨old, hist, u, n, access, rest⟩ := ih prior
      exact ⟨old, hist, u, n, access, .append rest thread valid go⟩
    unfold recordStepEvent at *
    cases ev : eventFor first tid t log.length with
    | none => simp [ev,prior] at seen
    | some event =>
      have eq : p = event := by simpa [ev,prior] using seen
      subst event
      have who := by_thread ev
      exact ⟨first, log, t, next, ⟨prev, by rw [who]; exact thread, by rw [who]; exact go,
        by rw [who]; exact ev, used⟩, .start⟩

private theorem raw_only (h : a ∈ rawCells base count kind) (cell : a.cell = .object ⟨o⟩ i) : False := by
  obtain ⟨_,_,rfl⟩ := List.mem_map.mp h
  contradiction

private theorem redex (used : a ∈ accesses tid s expr) (cell : a.cell = .object ⟨o⟩ i)
    (live : a.kind ≠ .initialize) : FieldAccess o i (.eval expr) := by
  unfold accesses at used
  split at used
  all_goals first | exact (raw_only used cell).elim | try simp only [List.mem_singleton] at used
  all_goals try contradiction
  all_goals try (subst a; contradiction)
  all_goals try (subst a; simp only [Cell.object.injEq, ObjId.mk.injEq] at cell; obtain ⟨rfl,rfl⟩ := cell; first | exact .read | exact .write)
  obtain ⟨_,_,rfl⟩ := List.mem_map.mp used
  exact (live rfl).elim

private theorem object_event (ev : eventFor w tid t k = some e) (used : a ∈ e.accesses)
    (cell : a.cell = .object ⟨o⟩ i) (live : a.kind ≠ .initialize) :
    FieldAccess o i t.control := by
  unfold eventFor at ev
  repeat' split at ev
  all_goals try contradiction
  all_goals try (cases ev; contradiction)
  all_goals try (cases ev; exact (raw_only used cell).elim)
  all_goals try (cases ev; simp at used; subst a; contradiction)
  all_goals simp_all [Option.bind_eq_some_iff]
  all_goals try (obtain ⟨_,_,_,_,rfl⟩ := ev; contradiction)
  obtain ⟨_,rfl⟩ := ev
  exact redex used cell live

private theorem same_locks (go : ThreadStep w tid t n) (access : FieldAccess o i t.control) :
    n.mutexes = w.mutexes := by
  cases go <;> try rfl
  all_goals simp_all
  all_goals cases access

/-- The scope name at the two endpoints suffices. In particular there is no
condition on the intervening threads or on the number of resize generations. -/
theorem same_scope_orders (checked : scopedAccess false program)
    (first : AtAccess program w₁ h₁ t₁ n₁ p a)
    (last : AtAccess program w₂ h₂ t₂ n₂ q b)
    (between : MachinePrefix n₁ (p :: h₁) w₂ h₂)
    (cell : a.cell = .object ⟨o⟩ i) (same : b.cell = a.cell)
    (mutable : mutableField i) (old : a.kind ≠ .initialize) (live : b.kind ≠ .initialize)
    (matching : scope t₁.frames = scope t₂.frames) : HB false h₂ p q := by
  have left := object_event first.event first.mem cell old
  have right := object_event last.event last.mem (same.trans cell) live
  obtain ⟨m, src, depth, owned⟩ := field_protected checked first.past first.thread left mutable
  obtain ⟨k, dst, held⟩ := field_protected checked last.past last.thread right mutable
  rw [src,dst] at matching
  cases matching
  have move := first.go
  unfold step at move
  split at move
  · contradiction
  rw [first.thread] at move
  have eq := same_locks (advance_sound (w := w₁) (tid := p.thread) (t := t₁) (w' := n₁) move) left
  exact mutex_orders ⟨depth, by rw [eq]; exact owned⟩ (event_time first.event)
    between held (event_time last.event)

/-- The guard is read from the receiver itself. Its identity is proved stable
even if the table head changes or the object becomes unreachable. -/
theorem immutable_preserved (checked : scopedAccess false program)
    (pre : MachinePrefix (start program initial) [] w h)
    (rest : MachinePrefix w h u tr) (fixed : mutableField i = false)
    (value : w.state.obj.lookup (⟨o⟩,i) = some v) : u.state.obj.lookup (⟨o⟩,i) = some v := by
  obtain ⟨now, past⟩ := (initial_ok checked).follow pre
  have below : o < w.state.next := by
    by_contra high
    rw [past.keep o i fixed (.inr (le_of_not_gt high))] at value
    contradiction
  rw [(now.follow rest).2.keep o i fixed (.inl below),value]

private theorem conflict_mutable (checked : scopedAccess false program)
    (first : AtAccess program w₁ h₁ t₁ n₁ p a)
    (last : AtAccess program w₂ h₂ t₂ n₂ q b)
    (cell : a.cell = .object ⟨o⟩ i) (same : b.cell = .object ⟨o⟩ i)
    (old : a.kind ≠ .initialize) (live : b.kind ≠ .initialize)
    (conflict : conflicts a b = true) : mutableField i := by
  cases fixed : mutableField i with
  | true => rfl
  | false =>
    have one := (world_ok checked first.past).immutable first.thread first.event first.mem cell fixed old
    have two := (world_ok checked last.past).immutable last.thread last.event last.mem same fixed live
    simp [conflicts,one,two] at conflict

/-- Two conflicting object accesses after initialization are ordered whenever
each access uses its own receiver's field zero. The proof derives immutability
of field zero and ownership of that mutex in both machine states. -/
theorem receiver_orders (checked : scopedAccess false program)
    (first : AtAccess program w₁ h₁ t₁ n₁ p a)
    (last : AtAccess program w₂ h₂ t₂ n₂ q b)
    (between : MachinePrefix n₁ (p :: h₁) w₂ h₂)
    (cell : a.cell = .object ⟨o⟩ i) (same : b.cell = .object ⟨o⟩ i)
    (old : a.kind ≠ .initialize) (live : b.kind ≠ .initialize)
    (conflict : conflicts a b = true)
    (left : ∀ m, mutableField i → scope t₁.frames = some m →
      w₁.state.obj.lookup (⟨o⟩,0) = some (.lit (.mutex m)))
    (right : ∀ m, mutableField i → scope t₂.frames = some m →
      w₂.state.obj.lookup (⟨o⟩,0) = some (.lit (.mutex m))) : HB false h₂ p q := by
  have mutable := conflict_mutable checked first last cell same old live conflict
  apply same_scope_orders checked first last between cell (same.trans cell.symm) mutable old live
  obtain ⟨m, hm, _⟩ := field_protected checked first.past first.thread
    (object_event first.event first.mem cell old) mutable
  obtain ⟨k, hk, _⟩ := field_protected checked last.past last.thread
    (object_event last.event last.mem same live) mutable
  have valid : invalidAccess w₁ p.thread = none := by
    have redex := object_event first.event first.mem cell old
    unfold invalidAccess
    rw [first.thread]
    obtain ⟨ctrl,frames,stack,status⟩ := t₁
    cases status <;> cases redex <;> rfl
  have stepOne := MachinePrefix.append (h := h₁) .start first.thread valid first.go
  simp only [recordStepEvent,first.event] at stepOne
  have mid := immutable_preserved checked first.past stepOne rfl (left m mutable hm)
  have prefixMid := MachinePrefix.append first.past first.thread valid first.go
  simp only [recordStepEvent,first.event] at prefixMid
  have kept := immutable_preserved checked prefixMid between rfl mid
  rw [right k mutable hk] at kept
  cases kept
  exact hm.trans hk.symm

/-- Local obligations on ordinary machine states. Object accesses need only
visibility of initialization. Raw cells also need a permission for subsequent
array stores. Each scoped mutation or lookup uses its receiver's field zero. -/
structure Layout (program : Expr) : Prop where
  memory : ∀ ⦃w h t n e a⦄, AtAccess program w h t n e a →
    Authorized w h e.thread a ∨
      ∃ o i, a.cell = .object ⟨o⟩ i ∧ a.kind ≠ .initialize ∧
        Permit a.cell .initialized (.thread e.thread) w h
  receiver : ∀ ⦃w h t n e a o i m⦄, AtAccess program w h t n e a →
    a.cell = .object ⟨o⟩ i → mutableField i → a.kind ≠ .initialize →
    scope t.frames = some m → w.state.obj.lookup (⟨o⟩,0) = some (.lit (.mutex m))

theorem Layout.ordered (layout : Layout program)
    (checked : scopedAccess false program) : Ordered program initial := by
  constructor
  intro w h tid t n e pre found go ev p a b mem used hit conflict
  have who := by_thread ev
  have last : AtAccess program w h t n e b :=
    ⟨pre, by rw [who]; exact found, by rw [who]; exact go, by rw [who]; exact ev, hit⟩
  rcases layout.memory last with ok | ⟨o,i,cell,live,visible⟩
  · exact ok.orders (event_time ev) mem used conflict
  have touch := (Bool.and_eq_true_iff.mp conflict).1
  by_cases init : a.kind = .initialize
  · exact visible.sees_initialization (event_time ev) mem used touch init
  have eq : a.cell = .object ⟨o⟩ i := by
    rw [cell] at touch
    simpa [overlaps] using touch
  obtain ⟨w₀,h₀,t₀,n₀,first,between⟩ := was_recorded pre mem used
  exact receiver_orders checked first last between eq cell init live conflict
    (fun _ mutable => layout.receiver first eq mutable init)
    (fun _ mutable => layout.receiver last cell mutable live)

/-- No checked program can free a raw block. A malformed pointer can still
give an invalid-memory diagnostic, which is separate from a data race. -/
private theorem never_freed (checked : scopedAccess false program)
    (past : MachinePrefix (start program initial) [] w h) :
    ∀ e ∈ h, ∀ base, e.action ≠ .freeRaw base := by
  induction past with
  | start => simp
  | @append w h tid t n prev found _ _ ih =>
    unfold recordStepEvent
    cases ev : eventFor w tid t h.length with
    | none => exact ih
    | some e =>
      intro p mem
      rcases List.mem_cons.mp mem with rfl | old
      · exact (world_ok checked prev).live found ev
      · exact ih p old

private theorem invalid (live : ∀ e ∈ h, ∀ base, e.action ≠ .freeRaw base) :
    invalidVerdict h tid p kind = .invalidMemory tid p kind := by
  unfold invalidVerdict
  rw [show List.find? _ h = none from by
    refine List.find?_eq_none.mpr ?_
    intro e mem
    split
    · exact (live e mem _ (by assumption)).elim
    · simp]

theorem Ordered.raceFree (ordered : Ordered program initial)
    (checked : scopedAccess false program) : RaceFree program := by
  intro w h tid err pre
  have ordinary : MachinePrefix (start program initial) [] w h := by
    suffices ∀ ⦃u tr⦄, PrefixSteps u tr w h → MachinePrefix (start program initial) [] u tr →
        MachinePrefix (start program initial) [] w h from this pre .start
    clear pre
    intro u tr steps old
    induction steps with
    | refl => exact old
    | @cons _ who first _ _ _ _ chosen _ ih =>
      cases valid : invalidAccess first who with
      | none =>
        rcases ordered.clear old who valid with blocked | ⟨_,_,ok,after⟩
        · rw [blocked] at chosen
          contradiction
        rw [ok] at chosen
        cases chosen
        exact ih after
      | some pair =>
        unfold checkedStep at chosen
        split at chosen
        · contradiction
        rw [valid] at chosen
        cases pair
        simp at chosen
  cases valid : invalidAccess w tid with
  | none =>
    rcases ordered.clear ordinary tid valid with blocked | ⟨_,_,ok,_⟩ <;> simp_all
  | some pair =>
    cases pair
    simp [checkedStep, valid, invalid (never_freed checked ordinary)]

theorem raceFree (layout : Layout program)
    (checked : scopedAccess false program) : RaceFree program :=
  (layout.ordered checked).raceFree checked

/-! ## A sequential build followed by arbitrary concurrent queries -/

private def Published (w : World) (h : List Event) : Prop :=
  WorldOK false w ∧ ∀ tid t, w.threads.lookup tid = some t →
    ∀ c, Permit c .immutable (.thread tid) w h

private def Building (w : World) (h : List Event) : Prop :=
  (∃ n, prepare (n+1) w) ∧ ∀ c, Permit c .exclusive (.thread ⟨0⟩) w h

private theorem building_step (pre : Building w h) (thread : w.threads.lookup tid = some t)
    (go : step tid w = some u) :
    tid = ⟨0⟩ ∧ ∃ n, prepare n u := by
  obtain ⟨⟨n, test⟩, _⟩ := pre
  rw [prepare] at test
  split at test
  · rename_i _ _ ts step0
    simp [ts,FMap.lookup] at thread
    rw [thread.1,step0] at go
    cases go
    exact ⟨thread.1,n,test⟩
  · contradiction

private theorem handover (test : prepare n w)
    (privateCells : ∀ c, Permit c .exclusive (.thread ⟨0⟩) w h) :
    Building w h ∨ Published w h := by
  cases n with
  | succ n => exact .inl ⟨⟨n,test⟩,privateCells⟩
  | zero =>
    obtain ⟨good,solo⟩ := readerReady_sound test
    refine .inr ⟨good, ?_⟩
    intro tid t thread c
    rw [solo tid t thread]
    exact .freeze (privateCells c)

private theorem inherited (go : ThreadStep w tid t u) (before : w.threads.lookup tid = some t)
    (after : u.threads.lookup k = some v) (i : Nat) :
    (∃ old, w.threads.lookup k = some old) ∨
      (u.mutexes = w.mutexes ∧ eventFor w tid t i = some ⟨i,tid,.spawn k,[]⟩) := by
  by_cases self : k = tid
  · subst k; exact .inl ⟨_,before⟩
  cases go
  case spawn fresh safe running ctrl =>
    by_cases child : k = ⟨w.nextThread⟩
    · exact .inr ⟨rfl,by simp [eventFor,running,ctrl,child]⟩
    · exact .inl ⟨v, by simpa [spawnWorld,lookup_insert_other,child,self] using after⟩
  all_goals
    exact .inl ⟨v, by simpa [localWorld, blockWorld, waitMutexWorld, putThread, publishWorld,
      acquireWorld, newMutexWorld, releaseWorld, observeWorld, illegalUnlockWorld,
      lookup_insert_other, self] using after⟩

private theorem published_step (ok : Published w h) (thread : w.threads.lookup tid = some t)
    (go : ThreadStep w tid t u) : Published u (recordStepEvent w tid t h) := by
  refine ⟨ok.1.preserve thread go, ?_⟩
  intro k v found c
  rcases inherited go thread found h.length with ⟨old, lookup⟩ | ⟨locks,spawn⟩
  · exact .advance (ok.2 _ _ lookup _) go (fun _ ev _ used _ => ok.1.read thread ev used)
  · simp only [recordStepEvent,spawn]
    exact .spawn (ok.2 _ _ thread _) locks rfl

private theorem phases (test : prepare n (start program initial))
    (pre : MachinePrefix (start program initial) [] w h) : Building w h ∨ Published w h := by
  induction pre with
  | start => exact handover test (fun _ => .fresh (by simp))
  | @append w h tid t u _ thread _ go ih =>
    have transition : ThreadStep w tid t u := by
      unfold step at go
      split at go
      · contradiction
      rw [thread] at go
      exact advance_sound go
    rcases ih with build | shared
    · obtain ⟨rfl,_,rest⟩ := building_step build thread go
      apply handover rest
      intro c
      apply Permit.advance (build.2 c) transition
      intro e ev _ _ _
      exact congrArg Carrier.thread (by_thread ev).symm
    · exact .inr (published_step shared thread transition)

/-- An executable check of just the sequential build and the syntax of the
continuation suffices. No post-publication execution is enumerated. -/
theorem prepared_raceFree (checked : scopedAccess false program)
    (test : prepare n (start program initial)) : RaceFree program := by
  apply Ordered.raceFree _ checked
  constructor
  intro w h tid t u e pre found go ev p a b mem used hit conflict
  suffices Authorized w h e.thread b from this.orders (event_time ev) mem used conflict
  rw [by_thread ev]
  rcases phases test pre with build | shared
  · rw [(building_step build found go).1]
    exact .inl (build.2 _)
  · exact .inr (.inl ⟨shared.1.read found ev hit, shared.2 _ _ found _⟩)

open Exceptions.Examples (int)

theorem get_readOnly (hm : readOnly map) (hk : readOnly key) : readOnly (get map key) := by
  change (true && (true && (readOnly map && (readOnly key && true)))) = true
  rw [hm,hk]
  rfl

theorem contains_readOnly (hm : readOnly map) (hk : readOnly key) : readOnly (contains map key) :=
  get_readOnly hm hk

theorem size_readOnly (hm : readOnly map) : readOnly (size map) :=
  Bool.and_eq_true_iff.mpr ⟨rfl,hm⟩

theorem isEmpty_readOnly (hm : readOnly map) : readOnly (isEmpty map) :=
  Bool.and_eq_true_iff.mpr ⟨size_readOnly hm,rfl⟩

/-- The constructor and insertion are Cjr− code. The client receives the
populated map in the variable "map". -/
def withEntry (value : Int) (client : Expr) : Expr :=
  .letE (some "map") (.letE (some "m") (newMap 1 1)
    (.seq (add (.var "m") (int 0) (int value)) (.var "m"))) client

set_option maxRecDepth 12000 in
set_option maxHeartbeats 2000000 in
set_option smartUnfolding false in

/-- Every read-only continuation of a real insertion, including recursive
and spawning clients. 489 counts only the steps before the client starts. -/
theorem withEntry_raceFree (value : Int) (client : Expr) (ok : readOnly client) :
    RaceFree (withEntry value client) := by
  apply prepared_raceFree (n := 489)
  · have update : scopedAccess false (add (.var "m") (int 0) (int value)) :=
      add_scoped rfl rfl rfl
    exact Bool.and_eq_true_iff.mpr ⟨Bool.and_eq_true_iff.mpr ⟨newMap_scoped 1 1,
      Bool.and_eq_true_iff.mpr ⟨update,rfl⟩⟩,readOnly_scoped ok⟩
  · change (true && (true && readOnly client) && true && true) = true
    rw [ok]
    rfl

/-- A separate query can be issued at every spawn, including on the same key. -/
def queries : List Int → Expr
  | [] => size (.var "map")
  | key :: ks => bindFuture "answer" (get (.var "map") (int key))
      (.struct [] [queries ks, getVar "answer"])

theorem queries_raceFree (value : Int) (keys : List Int) :
    RaceFree (withEntry value (queries keys)) := by
  apply withEntry_raceFree
  induction keys with
  | nil => rfl
  | cons key rest ih =>
    change (true && (true && (readOnly (queries rest) && true))) = true
    rw [ih]
    rfl

/-! ## Concurrent mixed workloads -/

/-- All operands, including callbacks, can themselves be scoped Cjr− expressions. -/
abbrev Operand := { e : Expr // scopedAccess false e }

inductive Call where
  | get (key : Operand)
  | contains (key : Operand)
  | size
  | isEmpty
  | add (key value : Operand)
  | addIfAbsent (key value : Operand)
  | replace (key value : Operand)
  | remove (key : Operand)
  | entryView (key callback : Operand)
  | iterator

def encodeCall : Call → Expr
  | .get k => get (.var "map") k.val
  | .contains k => contains (.var "map") k.val
  | .size => size (.var "map")
  | .isEmpty => isEmpty (.var "map")
  | .add k v => add (.var "map") k.val v.val
  | .addIfAbsent k v => addIfAbsent (.var "map") k.val v.val
  | .replace k v => replace (.var "map") k.val v.val
  | .remove k => remove (.var "map") k.val
  | .entryView k f => entryView (.var "map") k.val f.val
  | .iterator => iterator (.var "map")

private theorem Call.scoped (op : Call) : scopedAccess false (encodeCall op) := by
  have map : scopedAccess false (.var "map") := rfl
  cases op with
  | get k => exact get_scoped map k.property
  | contains k => exact contains_scoped map k.property
  | size => exact size_scoped map
  | isEmpty => exact isEmpty_scoped map
  | add k v => exact add_scoped map k.property v.property
  | addIfAbsent k v => exact addIfAbsent_scoped map k.property v.property
  | replace k v => exact replace_scoped map k.property v.property
  | remove k => exact remove_scoped map k.property
  | entryView k f => exact entryView_scoped map k.property f.property
  | iterator => exact iterator_scoped map

def worker : List Call → Expr
  | [] => unitExpr
  | op :: rest => .seq (encodeCall op) (worker rest)

def workers : List (List Call) → Expr
  | [] => unitExpr
  | job :: rest => bindFuture "job" (worker job) (.seq (workers rest) (getVar "job"))

private theorem workers_scoped (jobs : List (List Call)) : scopedAccess false (workers jobs) := by
  have job : ∀ ops, scopedAccess false (worker ops) := by
    intro ops
    induction ops with
    | nil => rfl
    | cons op _ ih => exact Bool.and_eq_true_iff.mpr ⟨op.scoped,ih⟩
  induction jobs with
  | nil => rfl
  | cons ops _ ih =>
    exact Bool.and_eq_true_iff.mpr ⟨job ops, Bool.and_eq_true_iff.mpr ⟨ih,rfl⟩⟩

def workload (capacity concurrency : Nat) (jobs : List (List Call)) : Expr :=
  .letE (some "map") (newMap capacity concurrency) (workers jobs)

theorem workload_scoped (capacity concurrency : Nat) (jobs : List (List Call)) :
    scopedAccess false (workload capacity concurrency jobs) :=
  Bool.and_eq_true_iff.mpr ⟨newMap_scoped capacity concurrency, workers_scoped jobs⟩

/-- No heap-layout hypothesis. Every conflicting pair of ordinary object
accesses after initialization has two live guards. If ordering fails, the
guards differ and at least one is not the mutex stored in its receiver. -/
theorem workload_fields {capacity concurrency : Nat} {jobs : List (List Call)}
    (first : AtAccess (workload capacity concurrency jobs) w₁ h₁ t₁ n₁ p a)
    (last : AtAccess (workload capacity concurrency jobs) w₂ h₂ t₂ n₂ q b)
    (between : MachinePrefix n₁ (p :: h₁) w₂ h₂)
    (cell : a.cell = .object ⟨o⟩ i) (same : b.cell = .object ⟨o⟩ i)
    (old : a.kind ≠ .initialize) (live : b.kind ≠ .initialize)
    (conflict : conflicts a b = true) :
    ∃ m k, Holds w₁ p.thread m ∧ Holds w₂ q.thread k ∧
      scope t₁.frames = some m ∧ scope t₂.frames = some k ∧
      (¬ HB false h₂ p q → m ≠ k ∧
        (w₁.state.obj.lookup (⟨o⟩,0) ≠ some (.lit (.mutex m)) ∨
         w₂.state.obj.lookup (⟨o⟩,0) ≠ some (.lit (.mutex k)))) := by
  have checked := workload_scoped capacity concurrency jobs
  have mutable := conflict_mutable checked first last cell same old live conflict
  obtain ⟨m, hm, held⟩ := field_protected checked first.past first.thread
    (object_event first.event first.mem cell old) mutable
  obtain ⟨k, hk, owned⟩ := field_protected checked last.past last.thread
    (object_event last.event last.mem same live) mutable
  refine ⟨m,k,held,owned,hm,hk,?_⟩
  intro bad
  constructor
  · rintro rfl
    exact bad (same_scope_orders checked first last between cell (same.trans cell.symm)
      mutable old live (hm.trans hk.symm))
  · by_cases left : w₁.state.obj.lookup (⟨o⟩,0) = some (.lit (.mutex m))
    · right
      intro right
      apply bad
      apply receiver_orders checked first last between cell same old live conflict
      · intro _ _ h; rw [hm] at h; cases h; exact left
      · intro _ _ h; rw [hk] at h; cases h; exact right
    · exact .inl left

/-- No bound on the number of workers, operations, key collisions or resizes.
The hypothesis covers publication of storage and the identity of the guard
for each shared mutable object. Actual lock ownership is a conclusion. -/
theorem workload_raceFree (capacity concurrency : Nat) (jobs : List (List Call))
    (layout : Layout (workload capacity concurrency jobs)) :
    RaceFree (workload capacity concurrency jobs) :=
  raceFree layout (workload_scoped _ _ _)

theorem custom_workload_raceFree (hash equal : Operand) (capacity concurrency : Nat)
    (jobs : List (List Call))
    (layout : Layout (.letE (some "map")
      (newWithKeyOps hash.val equal.val capacity concurrency) (workers jobs))) :
    RaceFree (.letE (some "map")
      (newWithKeyOps hash.val equal.val capacity concurrency) (workers jobs)) :=
  raceFree layout (Bool.and_eq_true_iff.mpr
    ⟨newWithKeyOps_scoped hash.val equal.val capacity concurrency hash.property equal.property,
      workers_scoped jobs⟩)

/-- Cursors are mutable and have no internal lock. Main traverses the empty
table, then blocks on its child, which touches the same cursor. -/
def sharedCursor : Expr :=
  .letE (some "map") (newMap 1 1)
    (.letE (some "cursor") (iterator (.var "map"))
      (bindFuture "f" (next (.var "cursor")) (.seq (next (.var "cursor")) (getVar "f"))))

private def raced : RunResult → Bool
  | .diagnostic (.raceError _) _ => true
  | _ => false

set_option maxRecDepth 16000 in
set_option maxHeartbeats 2000000 in
theorem sharedCursor_not_raceFree : ¬ RaceFree sharedCursor := by
  have bad : raced (runWith mainFirst 700 sharedCursor initial) := by decide +kernel
  intro safe
  cases eqn : runWith mainFirst 700 sharedCursor initial <;> simp [eqn, raced] at bad
  case diagnostic reason last =>
    cases reason <;> simp_all [RaceFree.no_run_race safe]

end Cjr.Concurrent.Examples.ConcurrentHashMap
