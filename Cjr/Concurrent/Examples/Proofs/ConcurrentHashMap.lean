import Cjr.Concurrent.Examples.ConcurrentHashMap
import Cjr.Concurrent.Examples.Proofs.Ordering

namespace Cjr.Concurrent.Examples.ConcurrentHashMap
open Race

private theorem thread_self (t : ThreadId) : (t == t) = true := by
  cases t with | mk i => exact decide_eq_true (rfl : i = i)
private theorem mutex_self (m : MutexId) : (m == m) = true := by
  cases m with | mk i => exact decide_eq_true (rfl : i = i)

/-- A history records only observable transitions. The predicate says which
future events of a thread already have a path from the earlier access. -/
private def Before (h : List Event) (p : Event) (tid : ThreadId) :=
  ∀ q : Event, h.length ≤ q.id → q.thread = tid → HB false h p q

private def Released (h : List Event) (p : Event) (m : MutexId) :=
  ∀ q : Event, h.length ≤ q.id → q.action = .acquire m → HB false h p q

private theorem direct_path (h : List Event) (edge : direct false p q) : HB false h p q := by
  induction h with
  | nil => exact .edge edge
  | cons _ _ ih => exact .skip ih

private theorem Before.tail (b : Before h p tid) (e : Event) : Before (e :: h) p tid :=
  fun q le same => .skip (b q (Nat.le_of_succ_le le) same)

private theorem after_self (time : p.id = h.length) : Before (p :: h) p p.thread := by
  intro q le same
  apply direct_path
  have lt : p.id < q.id := time.symm ▸ (show h.length < q.id from le)
  simp [direct, lt, same, thread_self]

private theorem after_sync (path : HB false h p e) (time : e.id = h.length) :
    Before (e :: h) p e.thread := by
  intro q le same
  apply HB.via path
  have lt : e.id < q.id := time.symm ▸ (show h.length < q.id from le)
  simp [direct, lt, same, thread_self]

private theorem on_release (b : Before h p tid) (time : e.id = h.length)
    (byOwner : e.thread = tid) (rel : e.action = .release m) : Released (e :: h) p m := by
  intro q le acq
  apply HB.via (b e time.ge byOwner)
  have lt : e.id < q.id := time.symm ▸ (show h.length < q.id from le)
  simp [direct, lt, rel, acq, mutex_self]

/-- The obligation moves with the mutex, including across any number of
unrelated actions, nested acquisitions, waits and retries. -/
private def Carried (w : World) (h : List Event) (p : Event) (m : MutexId) : Prop :=
  match w.mutexes.lookup m with
  | none => False
  | some .unlocked => Released h p m
  | some (.held owner _) => Before h p owner

private theorem Carried.keep (c : Carried w h p m) (same : n.mutexes.lookup m = w.mutexes.lookup m)
    (tid : ThreadId) (t : Thread) : Carried n (recordStepEvent w tid t h) p m := by
  unfold Carried at *
  rw [same]
  unfold recordStepEvent
  cases eventFor w tid t h.length with
  | none => exact c
  | some e =>
    cases a : w.mutexes.lookup m with
    | none => simp [a] at c
    | some lock =>
      cases lock with
      | unlocked =>
        have r : Released h p m := by simpa [a] using c
        exact fun q le acq => HB.skip (r q (Nat.le_of_succ_le le) acq)
      | held owner _ =>
        have b : Before h p owner := by simpa [a] using c
        exact b.tail e

private theorem Carried.step (c : Carried w h p m) (go : ThreadStep w tid t n) :
    Carried n (recordStepEvent w tid t h) p m := by
  cases go with
  | newMutex _ _ fresh =>
    apply c.keep
    have ne : m ≠ ⟨w.nextMutex⟩ := by
      rintro rfl
      simp [Carried, fresh] at c
    exact lookup_insert_other _ _ _ _ ne
  | lock running ctrl found ok =>
    rename_i lock newLock key body
    by_cases eq : m = key
    · subst key
      unfold Carried at *
      rw [found] at c
      simp only [acquireWorld, putThread, FMap.lookup_insert]
      cases lock with
      | unlocked =>
        cases ok
        simp only [recordStepEvent, eventFor, running, ctrl, found, ↓reduceIte]
        exact after_sync (c _ le_rfl rfl) rfl
      | held owner depth =>
        simp [Mutex.acquire] at ok
        obtain ⟨rfl, rfl⟩ := ok
        simpa [recordStepEvent, eventFor, running, ctrl, found] using c
    · exact c.keep (lookup_insert_other _ _ _ _ eq) tid t
  | unlock running ctrl found ok =>
    rename_i lock key nextLock
    by_cases eq : m = key
    · subst key
      unfold Carried at *
      rw [found] at c
      simp only [releaseWorld, observeWorld, putThread, FMap.lookup_insert]
      cases lock with
      | unlocked => contradiction
      | held owner depth =>
        by_cases isOwner : tid = owner
        · subst owner
          cases depth with
          | zero =>
            simp [Mutex.release] at ok
            subst nextLock
            simp only [recordStepEvent, eventFor, running, ctrl, found, ↓reduceIte]
            exact on_release c rfl rfl rfl
          | succ d =>
            simp [Mutex.release] at ok
            subst nextLock
            simpa [recordStepEvent, eventFor, running, ctrl, found] using c
        · simp [Mutex.release, isOwner] at ok
    · exact c.keep (lookup_insert_other _ _ _ _ eq) tid t
  | _ => exact c.keep rfl tid t



/-- A permission follows one location. Its carrier can be a thread, a mutex
or a future. Transfer through a future requires a successful get. -/
inductive Carrier where
  | thread (tid : ThreadId)
  | mutex (mid : MutexId)
  | future (fid : FutureId)

inductive Sharing where
  | exclusive
  | immutable
  | guarded (mid : MutexId)
  /-- Tracks publication of initialization, leaving subsequent loads and stores
  to the scoped locking proof. -/
  | initialized

def Holds (w : World) (tid : ThreadId) (m : MutexId) : Prop :=
  ∃ depth, w.mutexes.lookup m = some (.held tid depth)

/-- Permissions for a single access. Construction uses exclusive access,
including the stores that populate the raw arrays before publication. -/
def Allowed (mode : Sharing) (owner : Carrier) (w : World) (e : Event) (a : Access) : Prop :=
  match mode with
  | .exclusive => owner = .thread e.thread
  | .immutable => a.kind = .read
  | .guarded m => Holds w e.thread m
  | .initialized => a.kind = .read ∨ a.kind = .write

/-- Local rules for auditing one cell in the operational semantics. A derivation
may begin at allocation or at any prefix before this cell has been touched.
There is no test of the race detector or of paths through the event graph. -/
inductive Permit (cell : Cell) : Sharing → Carrier → World → List Event → Prop where
  | fresh (unused : ∀ e ∈ h, ∀ a ∈ e.accesses, overlaps a.cell cell = false) :
      Permit cell .exclusive (.thread tid) w h
  | freeze (old : Permit cell .exclusive owner w h) :
      Permit cell .immutable owner w h
  | markInitialized (old : Permit cell .exclusive owner w h) :
      Permit cell .initialized owner w h
  | guard (old : Permit cell .exclusive owner w h) :
      Permit cell (.guarded m) owner w h
  | deposit (old : Permit cell mode (.thread tid) w h) (held : Holds w tid m) :
      Permit cell mode (.mutex m) w h
  | take (old : Permit cell mode (.mutex m) w h) (held : Holds w tid m) :
      Permit cell mode (.thread tid) w h
  | advance (old : Permit cell mode owner w h) (step : ThreadStep w tid t n)
      (access : ∀ e, eventFor w tid t h.length = some e →
        ∀ a ∈ e.accesses, overlaps a.cell cell = true → Allowed mode owner n e a) :
      Permit cell mode owner n (recordStepEvent w tid t h)
  | spawn (old : Permit cell mode (.thread tid) w h)
      (same : n.mutexes = w.mutexes) (event : e = ⟨h.length, tid, .spawn child, []⟩) :
      Permit cell mode (.thread child) n (e :: h)
  | publish (old : Permit cell mode (.thread tid) w h)
      (same : n.mutexes = w.mutexes) (event : e = ⟨h.length, tid, .publish fid, []⟩) :
      Permit cell mode (.future fid) n (e :: h)
  | observe (old : Permit cell mode (.future fid) w h)
      (same : n.mutexes = w.mutexes) (event : e = ⟨h.length, tid, .observe fid, []⟩) :
      Permit cell mode (.thread tid) n (e :: h)

private def Sent (h : List Event) (p : Event) (f : FutureId) :=
  ∀ q : Event, h.length ≤ q.id → q.action = .observe f → HB false h p q

private def Knows (w : World) (h : List Event) (p : Event) : Carrier → Prop
  | .thread tid => Before h p tid
  | .mutex m => Carried w h p m
  | .future f => Sent h p f

private def SharedPast (w : World) (h : List Event) (p : Event) (a : Access) : Sharing → Prop
  | .exclusive => False
  | .immutable => a.kind = .read
  | .guarded m => Carried w h p m
  | .initialized => a.kind = .read ∨ a.kind = .write

private def Invariant (cell : Cell) (mode : Sharing) (owner : Carrier)
    (w : World) (h : List Event) :=
  ∀ p ∈ h, ∀ a ∈ p.accesses, overlaps a.cell cell = true →
    Knows w h p owner ∨ SharedPast w h p a mode

private theorem Before.deposit (b : Before h p tid) (held : Holds w tid m) :
    Carried w h p m := by
  obtain ⟨_, eq⟩ := held
  simpa [Carried, eq] using b

private theorem Carried.take (c : Carried w h p m) (held : Holds w tid m) :
    Before h p tid := by
  obtain ⟨_, eq⟩ := held
  simpa [Carried, eq] using c

private theorem Knows.step (known : Knows w h p owner) (go : ThreadStep w tid t n) :
    Knows n (recordStepEvent w tid t h) p owner := by
  cases owner with
  | mutex => exact Carried.step known go
  | thread =>
    unfold recordStepEvent
    split
    · exact known
    · exact Before.tail known _
  | future f =>
    unfold recordStepEvent
    split
    · exact known
    · exact fun q le obs => HB.skip (known q (Nat.le_of_succ_le le) obs)

private theorem SharedPast.step (prior : SharedPast w h p a mode) (go : ThreadStep w tid t n) :
    SharedPast n (recordStepEvent w tid t h) p a mode := by
  cases mode with
  | guarded => exact Carried.step prior go
  | _ => exact prior

theorem event_time (ev : eventFor w tid t i = some e) : e.id = i := by
  unfold eventFor at ev
  repeat' split at ev
  all_goals simp_all
  all_goals try simp only [Option.bind_eq_some_iff, Option.some.injEq] at ev
  all_goals grind


private theorem SharedPast.extend (prior : SharedPast w h p a mode) (same : n.mutexes = w.mutexes) :
    SharedPast n (e :: h) p a mode := by
  cases mode with
  | guarded m =>
    change Carried _ _ _ _ at prior ⊢
    unfold Carried at *
    rw [same]
    split at prior
    · exact prior
    · exact fun q le acq => HB.skip (prior q (Nat.le_of_succ_le le) acq)
    · exact Before.tail prior _
  | _ => exact prior

private theorem Invariant.transfer (inv : Invariant cell mode owner w h)
    (same : n.mutexes = w.mutexes) (empty : e.accesses = [])
    (pass : ∀ p, Knows w h p owner → Knows n (e :: h) p receiver) :
    Invariant cell mode receiver n (e :: h) := by
  intro p member a used hit
  rcases List.mem_cons.mp member with rfl | old
  · simp [empty] at used
  · exact (inv p old a used hit).imp (pass p) (fun prior => prior.extend same)

private theorem Invariant.advance (inv : Invariant cell mode owner w h)
    (go : ThreadStep w tid t n)
    (access : ∀ e, eventFor w tid t h.length = some e →
      ∀ a ∈ e.accesses, overlaps a.cell cell = true → Allowed mode owner n e a) :
    Invariant cell mode owner n (recordStepEvent w tid t h) := by
  intro p member a used hit
  by_cases old : p ∈ h
  · exact (inv p old a used hit).imp (fun known => known.step go) (fun prior => prior.step go)
  unfold recordStepEvent at *
  cases ev : eventFor w tid t h.length with
  | none => simp [ev, old] at member
  | some e =>
    have eq : p = e := by simpa [ev, old] using member
    subst e
    have ok := access p ev a used hit
    have own := after_self (event_time ev)
    cases mode with
    | exclusive =>
      change owner = _ at ok
      subst owner
      exact .inl own
    | immutable | initialized => exact .inr ok
    | guarded => exact .inr (own.deposit ok)

private theorem Permit.sound (perm : Permit cell mode owner w h) :
    Invariant cell mode owner w h := by
  induction perm with
  | fresh unused =>
    intro p mem a used hit
    rw [unused p mem a used] at hit
    contradiction
  | freeze _ ih | guard _ ih | markInitialized _ ih =>
    intro p mem a used hit
    exact .inl ((ih p mem a used hit).resolve_right (fun bad => bad))
  | deposit _ held ih =>
    intro p mem a used hit
    exact (ih p mem a used hit).imp_left (fun b => Before.deposit b held)
  | take _ held ih =>
    intro p mem a used hit
    exact (ih p mem a used hit).imp_left (fun c => Carried.take c held)
  | advance _ step ok ih => exact ih.advance step ok
  | spawn _ same eq ih =>
    subst_vars
    apply ih.transfer same rfl
    intro p known q le child
    apply HB.via (known _ le_rfl rfl)
    simp [direct, child, thread_self, show _ < q.id from le]
  | publish _ same eq ih =>
    subst_vars
    apply ih.transfer same rfl
    intro p known q le observed
    apply HB.via (known _ le_rfl rfl)
    have self (f : FutureId) : (f == f) = true := by
      cases f with | mk i => exact decide_eq_true (rfl : i = i)
    simp [direct, observed, self, show _ < q.id from le]
  | observe _ same eq ih =>
    subst_vars
    apply ih.transfer same rfl
    intro p known
    exact after_sync (known _ le_rfl rfl) rfl

/-- A private construction step, an immutable read, or an access inside the
designated critical section. The choice of mode may differ for each cell. -/
def Authorized (w : World) (h : List Event) (tid : ThreadId) (a : Access) :=
  Permit a.cell .exclusive (.thread tid) w h ∨
  (a.kind = .read ∧ Permit a.cell .immutable (.thread tid) w h) ∨
  ∃ m, Holds w tid m ∧ Permit a.cell (.guarded m) (.thread tid) w h

theorem Authorized.orders (ok : Authorized w h q.thread b) (time : q.id = h.length)
    (mem : p ∈ h) (used : a ∈ p.accesses) (conflict : conflicts a b = true) :
    HB false h p q := by
  obtain ⟨hit, kinds⟩ := Bool.and_eq_true_iff.mp conflict
  suffices Before h p q.thread from this q time.ge rfl
  rcases ok with priv | ⟨read, shared⟩ | ⟨m, held, guarded⟩
  · exact (priv.sound p mem a used hit).resolve_right (fun bad => bad)
  · rcases shared.sound p mem a used hit with sees | both
    · exact sees
    · change a.kind = .read at both
      rw [both, read] at kinds
      contradiction
  · rcases guarded.sound p mem a used hit with sees | carried
    · exact sees
    · exact Carried.take carried held


/-- A client obligation on the ordinary machine. The permission concerns the
next access only. All ordinary interleavings, including the first attempt
that would be rejected by a monitor, are in scope. -/
structure Disciplined (program : Expr) (s : State := Exceptions.Examples.initial) : Prop where
  valid : ∀ ⦃w h tid⦄, MachinePrefix (start program s) [] w h → invalidAccess w tid = none
  access : ∀ ⦃w h tid t n e⦄, MachinePrefix (start program s) [] w h →
    w.threads.lookup tid = some t → step tid w = some n →
    eventFor w tid t h.length = some e → ∀ a ∈ e.accesses, Authorized w h e.thread a

theorem Disciplined.orders (ok : Disciplined program s) (pre : MachinePrefix (start program s) [] w h)
    (found : w.threads.lookup tid = some t) (go : step tid w = some n)
    (ev : eventFor w tid t h.length = some e)
    (mem : p ∈ h) (used : a ∈ p.accesses) (hit : b ∈ e.accesses) (conflict : conflicts a b = true) :
    HB false h p e :=
  (ok.access pre found go ev b hit).orders (event_time ev) mem used conflict

/-- The visibility of the construction of an object does not depend on
which locks protect later mutations. -/
theorem Permit.sees_initialization (ok : Permit cell .initialized (.thread q.thread) w h)
    (time : q.id = h.length) (mem : p ∈ h) (used : a ∈ p.accesses)
    (hit : overlaps a.cell cell = true) (init : a.kind = .initialize) : HB false h p q := by
  rcases ok.sound p mem a used hit with sees | regular
  · exact sees q time.ge rfl
  · change a.kind = .read ∨ a.kind = .write at regular
    simp [init] at regular

/-- Two endpoints with the same mutex are ordered regardless of intervening
operations, including operations by clients outside the map. -/
theorem mutex_orders {p q : Event} (first : Holds n p.thread m)
    (time : p.id = trace.length) (between : MachinePrefix n (p :: trace) w h)
    (last : Holds w q.thread m) (now : q.id = h.length) : HB false h p q := by
  have keep : ∀ ⦃u g v k⦄, MachinePrefix u g v k → Carried u g p m → Carried v k p m := by
    intro u g v k steps initial
    induction steps with
    | start => exact initial
    | append _ found _ go ih =>
      unfold step at go
      split at go
      · contradiction
      rw [found] at go
      exact ih.step (advance_sound go)
  exact (keep between ((after_self time).deposit first)).take last q now.ge rfl

/-- The ordinary execution criterion includes the proposed next operation. -/
structure Ordered (program : Expr) (s : State) : Prop where
  orders : ∀ ⦃w h tid t n e⦄, MachinePrefix (start program s) [] w h →
    w.threads.lookup tid = some t → step tid w = some n →
    eventFor w tid t h.length = some e → ∀ ⦃p a b⦄, p ∈ h → a ∈ p.accesses →
    b ∈ e.accesses → conflicts a b = true → HB false h p e

theorem Ordered.clear (ok : Ordered program s)
    (pre : MachinePrefix (start program s) [] w h) (tid : ThreadId) (valid : invalidAccess w tid = none) :
    checkedStep h tid w = none ∨ ∃ n tr, checkedStep h tid w = some (.ok (n,tr)) ∧
      MachinePrefix (start program s) [] n tr := by
  unfold checkedStep
  split
  · exact .inl rfl
  rw [valid]
  cases go : step tid w with
  | none => exact .inl rfl
  | some n =>
    cases found : w.threads.lookup tid with
    | none => exact .inl rfl
    | some t =>
      refine .inr ⟨n, _, ?_, .append pre found valid go⟩
      cases ev : eventFor w tid t h.length with
      | none => simp [recordStepEvent, ev]
      | some e =>
        have clear : detect false h e = none := by
          cases d : detect false h e with
          | none => rfl
          | some err =>
            obtain ⟨mem, rfl, _, bad, used, hit, conflict⟩ := detect_witness d
            exact False.elim (bad (ok.orders pre found go ev mem used hit conflict))
        simp [recordStepEvent, ev, verdict, clear]

theorem Ordered.safe (ok : Ordered program s)
    (valid : ∀ ⦃w h tid⦄, MachinePrefix (start program s) [] w h → invalidAccess w tid = none) :
    Verification.SafeFrom (start program s) [] := by
  suffices ∀ ⦃first initial⦄, MachinePrefix (start program s) [] first initial →
      Verification.SafeFrom first initial from this .start
  intro first initial ordinary w h tid err pre
  induction pre with
  | refl =>
    rcases ok.clear ordinary tid (valid ordinary) with none | ⟨_, _, good, _⟩ <;> simp_all
  | cons picked _ ih =>
    have ⟨who, chosen⟩ : ∃ who, checkedStep _ who _ = _ := ⟨_, picked⟩
    rcases ok.clear ordinary who (valid ordinary) with none | ⟨_, _, good, past⟩
    · rw [none] at chosen
      contradiction
    · rw [good] at chosen
      cases chosen
      exact ih past

theorem Disciplined.raceFree (ok : Disciplined program s) : RaceFree program s :=
  raceFree_of_safe (Ordered.safe (program := program) (s := s) ⟨by
    intro w h tid t n e pre found go ev p a b mem used hit conflict
    exact ok.orders pre found go ev mem used hit conflict⟩ ok.valid)

end Cjr.Concurrent.Examples.ConcurrentHashMap
