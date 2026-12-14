import Scheduling.Boundaries

namespace Scheduling
open ICS

private def calendars : List ByteArray :=
  [(include_str "../upstream/environment/inputs/alice_calendar.ics").toUTF8,
   (include_str "../upstream/environment/inputs/bob_calendar.ics").toUTF8,
   (include_str "../upstream/environment/inputs/carol_calendar.ics").toUTF8]

private def config : Except String Roster := do
  let json ← Lean.Json.parse (include_str "../benchmark.json")
  Lean.fromJson? json

private def inputs : List Bytes := calendars.map unpackBytes

private def referenceAttach := attachWith referenceCalendar

private theorem attach_eq_reference : attach = referenceAttach := by
  rw [attach, referenceAttach, funext calendar_eq_reference]

private def fixture : Except String (Request × List Attendee) := do
  let roster ← config
  let q ← roster.request
  return (q, ← referenceAttach q.attendees inputs)

private def checkFeasible (q : Request) (m : Nat) : Bool :=
  decide (q.firstMinute ≤ m ∧ m < q.endMinute) && q.hard.holds ⟨m, q.duration⟩

private def witnessMinute : Nat :=
  ((UTC.read (utf8 "20240117T110000Z")).getD 0) / 60

private def envelope (r : Roster) : Envelope :=
  ⟨r.title, r.organizer, "fixture@cjrminus", 63841086000⟩

private def inRange (n : Nat) : Decidable (UTC.inRange n) := by
  unfold UTC.inRange
  infer_instance

private def fixtureReady : Bool :=
  match config, fixture with
  | .ok r, .ok (q, as) =>
    admissible q (envelope r) && @decide _ (inRange (envelope r).stampSecond) &&
      @decide _ (inRange (q.endMinute * 60)) &&
      checkFeasible {q with attendees := as} witnessMinute
  | _, _ => false

/-- The finite check includes JSON and UTF-8 operations from Lean's runtime. -/
private theorem fixture_ready : fixtureReady = true := by native_decide

/-- This decision uses the independent minimum specification. The operational
search is related to it by `runSearch_eq`. -/
private def expectedStart : Bool :=
  match fixture with
  | .ok (q, as) =>
    ((solution {q with attendees := as}).map (· % (q.endMinute + 1))) == some witnessMinute
  | .error _ => false

private theorem fixture_optimum : expectedStart = true := by native_decide

/-- The preferred earliest result of the CJR search on the original calendars
is 2024-01-17 11:00 UTC. It uses the pinned roster's ranking rules. -/
theorem original_benchmark_selects_start :
    ∃ (r : Roster) (q : Request) (as : List Attendee),
      config = .ok r ∧ r.request = .ok q ∧ attach q.attendees inputs = .ok as ∧
      runSearch {q with attendees := as} = some witnessMinute := by
  have h := fixture_optimum
  unfold expectedStart fixture at h
  cases hr : config with
  | error e => simp [hr, Bind.bind, Except.bind] at h
  | ok r =>
    cases hq : r.request with
    | error e => simp [hr, hq, Bind.bind, Except.bind] at h
    | ok q =>
      cases ha : referenceAttach q.attendees inputs with
      | error e => simp [hr, hq, ha, Bind.bind, Except.bind] at h
      | ok as =>
        refine ⟨r, q, as, rfl, hq, attach_eq_reference ▸ ha, ?_⟩
        rw [runSearch_eq]
        simpa [hr, hq, ha, Bind.bind, Except.bind, Pure.pure, Except.pure] using h

/-- The original calendar bytes decode, and a feasible slot exists. The CJR
search and writer therefore produce output on these bytes. The envelope uses
a representative valid clock value and identifier. -/
theorem original_benchmark_produces_output :
    ∃ (r : Roster) (q : Request) (output : ByteArray),
      config = .ok r ∧ r.request = .ok q ∧
      scheduleBytes q calendars (envelope r) = .ok (some output) := by
  have h := fixture_ready
  unfold fixtureReady fixture at h
  cases hr : config with
  | error e => simp [hr] at h
  | ok r =>
    cases hq : r.request with
    | error e => simp [hr, hq, Bind.bind, Except.bind] at h
    | ok q =>
      cases ha : referenceAttach q.attendees inputs with
      | error e => simp [hr, hq, ha, Bind.bind, Except.bind] at h
      | ok as =>
        simp [hr, hq, ha, Bind.bind, Except.bind, Pure.pure, Except.pure,
          checkFeasible, ← mem_grid, and_assoc] at h
        have hd : Decoded q.attendees inputs as :=
          (attach_iff _ _ _).mp (attach_eq_reference ▸ ha)
        have hf : Feasible {q with attendees := as} witnessMinute := by
          apply (feasible_iff _ _).mpr
          exact h.2.2.2
        obtain ⟨bs, hb⟩ := feasible_from_bytes h.1 hd h.2.1 h.2.2.1 ⟨_, hf⟩
        refine ⟨r, q, pack bs, rfl, hq, ?_⟩
        change (schedule q inputs (envelope r)).map (Option.map pack) = _
        rw [hb]
        rfl

end Scheduling
