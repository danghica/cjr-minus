# Upstream scheduling benchmark

The extracted Cangjie scheduler passed **3/3** verifier cases on the original
calendars and selected **17 January 2024, 11:00–12:00 UTC**.
[Results](../../results/linux/constraints-scheduling/run.81Qedp/ctrf.json)
· [Generated Cangjie](../../results/linux/constraints-scheduling/run.81Qedp/schedule.cj)

## Earlier run

**Initial result on the original calendars: 0 passed, 3 failed.** The scheduler exited with status 1 while reading Alice’s calendar. Its parser reported `missing colon on content line` on the blank separator at line 6. All three verifier tests then encountered a missing `meeting_scheduled.ics`. The first test completed its input-integrity checks before trying to read the output. [Verifier results](ctrf.json)

The calendars in [environment/inputs](environment/inputs) and both [test scripts](tests) were retrieved from revision `2fd12b88aafdd04a52c298e3940bcb189f9766d6`. All five files matched their upstream Git blob hashes after the run. [Pinned benchmark](https://github.com/harbor-framework/terminal-bench-2/tree/2fd12b88aafdd04a52c298e3940bcb189f9766d6/constraints-scheduling)

## Diagnostic run

Removing only empty lines from temporary copies of the three calendars allowed the same scheduler and benchmark roster to produce **Wednesday, January 17, 2024, 11:00–12:00 UTC**. The verifier checked that output against byte-identical copies of the original calendars. All three tests passed, covering event structure and attendees, hard constraints and conflicts, and earliest-slot selection and preferences. [Diagnostic verifier results](diagnostic-ctrf.json)

## Execution environment

The local run used macOS, Python 3.13.9, pytest 8.4.1, and pytest-json-ctrf 0.3.5. It ran the original `test_outputs.py` directly with the package versions pinned in `test.sh`. A pytest adapter mapped the module’s absolute `/app` paths to a temporary directory. The benchmark roster pointed to the corresponding local input files. The Ubuntu setup and reward-file commands in `test.sh` were not run.
