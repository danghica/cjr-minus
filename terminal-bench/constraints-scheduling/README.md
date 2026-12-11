# General meeting scheduler

The scheduler takes a UTC search horizon, a positive duration in minutes, working hours, an ordered list of preference tiers, and one calendar per attendee. It supports any finite, nonempty roster. The January 2024 example is a data file loaded through the same interface as any other request. [Benchmark roster](benchmark.json) · [Original task](https://github.com/harbor-framework/terminal-bench-2/blob/main/constraints-scheduling/instruction.md)

## Run

From the repository root, run the proof audit, extract and compile the Cangjie
scheduler, and run the original verifier in Docker.

```sh
terminal-bench/run-all.sh --local constraints-scheduling
```

The runner saves the generated source, executable, calendar and verifier
results under `terminal-bench/results/linux/constraints-scheduling/`. The
extracted executable accepts a serialized request, raw calendar bytes and an
envelope. Use `--native /path/to/schedule-cjr` with the roster CLI to supply those
inputs from JSON and files. For the Lean reference CLI, build with the pinned
Lean toolchain.

```sh
lake build schedule
lake exe schedule --roster /path/to/roster.json --output /path/to/meeting.ics
```

Running `lake exe schedule` uses the embedded benchmark roster, reads its three input files under `/app`, and writes `/app/meeting_scheduled.ics`. Calendar paths in a custom roster resolve relative to that roster's directory. The CLI returns 0 after publishing a meeting, 2 when no slot is feasible, and 1 on invalid input or an I/O error. It opens input files read-only, checks output aliases by file identity, and replaces the output atomically on success.

## Roster format

This request schedules a 25-minute Friday review in a two-week horizon. Adding another attendee requires an additional roster entry and calendar file.

```json
{
  "startUTC": "20270201T000000Z",
  "endUTC": "20270215T000000Z",
  "durationMinutes": 25,
  "title": "Design review",
  "organizer": "coordinator@example.org",
  "businessHours": [{"days": [5], "opens": "10:00", "closes": "16:00"}],
  "priorities": ["preferred-hours"],
  "attendees": [{
    "email": "reviewer@example.org",
    "calendar": "reviewer.ics",
    "availability": [{"days": [5], "opens": "10:30", "closes": "15:00"}],
    "preferences": [{
      "tier": "preferred-hours",
      "windows": [{"days": [5], "opens": "13:00", "closes": "15:00"}]
    }]
  }]
}
```

- `startUTC` is inclusive. A meeting may finish exactly at `endUTC`. Both horizon endpoints are whole UTC minutes in years 0001–9999. Candidate starts advance by one minute.
- Weekdays use ISO numbering, Monday 1 through Sunday 7. Each candidate must fit entirely within a listed business window and within one availability window for each attendee. Windows belong to a single UTC day and may close at `24:00`. An empty list of availability windows means unavailable.
- Optional `breaks` use the same weekly-window syntax. Input events and breaks use half-open intervals. Touching endpoints are legal unless a buffer applies. A buffer such as `{"after":"16:45","minutes":15}` reserves a gap after each qualifying existing or proposed meeting. The gap may extend beyond working hours.
- A preference can contain `avoidDays`, `windows`, or both. The scheduler counts each attendee at most once per tier. It minimizes these counts in the order given by `priorities`, then takes the earliest start. Omitting the tiers gives strictly earliest-feasible scheduling. Unlisted tiers are informational. In the benchmark, Monday avoidance ranks first, Alice's morning window second, and Bob's afternoon preference has no effect.
- Email addresses are unique in the roster, ignoring case. The supported mailbox profile uses ASCII dot-separated local atoms with letters, digits, plus, underscore or hyphen, and DNS-style domain labels. Titles support UTF-8, escaped iCalendar text punctuation, and newlines.

## Calendar profile

The reader accepts UTF-8 calendars with CRLF or LF and unfolded or folded content lines. Each VEVENT contributes one busy interval with explicit UTC DTSTART and DTEND, in either order, with an end strictly after the start. It preserves seconds and accepts events spanning the horizon. An empty VCALENDAR represents a free calendar. Unsupported interval representations, recurrence, time zones, and non-opaque or cancelled events produce an error.

Empty separator lines are accepted. A folded continuation must follow a content line and cannot begin after an empty separator.

The writer emits a single VEVENT in an iCalendar 2.0 calendar. It includes UID, UTC DTSTAMP, DTSTART and DTEND, summary, organizer, and one ATTENDEE for each roster entry. It folds long lines on UTF-8 boundaries and uses CRLF throughout. [RFC 5545](https://www.rfc-editor.org/rfc/rfc5545.html)

## Formal requirements

The [scheduling theorem reference](theorem-reference.html) maps each of the ten technical requirements to its Lean statements, with LLM explanations and a dependency graph. It opens offline.

`standaloneSchedule_matches` proves under the CJR operational semantics that
the standalone program preserves the initial state and returns the exact
`scheduleBytes` result for every request, list of raw calendar byte arrays and
envelope. This includes errors, infeasibility and every byte of a successful
calendar. CJR evaluates validation, unfolding, UTF-8 decoding, property
classification, Gregorian arithmetic, search and rendering.
[Standalone equivalence theorem](Scheduling/RuntimeApplication.lean)

The native build embeds the proved CJR expression in a Cangjie evaluator over
the pure fragment. Lean checks the scheduler against the CJR semantics. The
native run depends on the graph exporter, the evaluator and Cangjie toolchain.
The roster CLI parses JSON, reads files, obtains the timestamp and UID, and
publishes the returned bytes atomically.
[Exporter](Export.lean) · [Cangjie evaluator](Runtime.cj) · [File CLI](ScheduleCLI.lean)

- **File-to-file result.** `technical_requirements` relates successful output bytes to the original input calendars, the complete roster, the chosen minute, duration, preference ordering, and required calendar lines. `written_bytes_exact` proves packing the result into the byte array preserves every octet. [End-to-end statement](Scheduling/Boundaries.lean) · [Byte transport](Scheduling/Transport.lean)
- **Input events.** `calendar_iff` characterizes successful decoding by an event grammar. `attach_iff` pairs each calendar with its attendee. `physical_lossless` and `timestamp_correct` cover the CJR byte splitter and time fields. [Calendar grammar](Scheduling/Grammar.lean) · [Lexer](Scheduling/Lexer.lean)
- **Feasibility and minute granularity.** `mem_grid` characterizes exactly which whole minutes are searched. `run_optimal`, `window_iff`, and `clearOf_iff` cover business hours in UTC, each attendee's availability, conflicts and buffers. `search_correct` proves state-preserving evaluation of the composed search expression. [Search](Scheduling/Search.lean) · [Ordering and availability](Scheduling/Order.lean)
- **Ranking, earliest start and exhaustion.** `run_optimal` proves lexicographic optimality and earliest start within the winning rank. `earliest_without_ranked_preferences` and `informational_ignored` give the two special cases. `no_slot_from_bytes` characterizes exhaustion, and `feasible_from_bytes` proves a feasible valid request with representable timestamps produces output. [Requirement statements](Scheduling/Requirements.lean)
- **Output syntax and UTC.** `required_headers_event_attendees` specifies the logical lines independently of the writer. `boundary_bytes` fixes the literal first and last physical lines. `chunks_contents` proves folding preserves contents and line bounds. `read_formatted` proves emitted UTC fields decode to the intended second. [Writer](Scheduling/Writer.lean) · [Gregorian and decimal proofs](Scheduling/UTC.lean)

## Check

Run `terminal-bench/constraints-scheduling/check-formal.sh` to check proofs without compiling a Cangjie program or running a verifier. `Scheduling.original_benchmark_produces_output` proves that the original calendar files and benchmark roster yield a meeting for a valid fixture envelope. It uses a finite Lean native certificate for parsing the files and checking a feasibility witness. General correctness and existence follow from the existing operational proofs without that certificate.

To run this scheduler alongside the other local submissions and the complete
upstream reference suite, use `terminal-bench/run-all.sh` from the repository
root. See [shared environment setup](../RUNNING.md).

```sh
terminal-bench/constraints-scheduling/check.sh
```

The command builds the application, audits the Lean proofs for unexpected axioms, then runs CLI regressions on temporary calendars. Set `SCHEDULE_NATIVE` to the compiled Cangjie executable to run the same regressions through the native scheduler. These cover changed attendee counts, duration, dates and preference ordering, second-level conflicts, folded UTF-8 output, late buffers, infeasibility, rejected recurrence, and read-only input handling. The original Terminal-Bench calendars and verifier are available with the [upstream test results](upstream/README.md).
