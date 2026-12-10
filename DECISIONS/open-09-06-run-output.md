<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-09-06 A recorded run of an exported program

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open (engine owner). Not blocking. Recorded 2026-12-01 by the chapter 09 fixer, round 1.

## Evidence

Lesson 09-06 LAB has the learner export `my-proofs/`, then run `printf '30\n4\nx\n17\n' | lake exe sortlines` and `printf '4_2\n 42\n-3\n007\n' | lake exe sortlines`. Round 0 quoted the program's output in a hand-typed `text` fence and a fold ("It printed 7 and 42"). Nothing in `generated/` records a run of a built executable: `./prove dev facts` elaborates files and records `#eval` values, not `lake exe` output.

## What the chapter does now

The lesson quotes `sortNumbers` on the same input lines through `{{fact 09-recursion-and-specs/demos/SortLinesRuns#run1 eval}}` and `#run2`, from `demos/SortLinesRuns.lean` (a copy of the program's pure part), and says the program prints that list one number per line. `examples/SortLines.lean` checks both lists with `#guard`. The `#eval` lines left `SortLines.lean`, so a built `sortlines` no longer replays them.

## Request

A way to record a program run as a generated fact: for example a `run.toml` beside an example (`exe`, `stdin`, expected exit code) that `./prove dev facts --env` builds in a temporary Lake project on the pin and records under `generated/out/…/<name>.run.txt`, quotable with `{{output}}`. The lesson would then quote the real output of `lake exe sortlines`.

## Chapter applied (fixer round 2, 2026-12-01)

Learner prose no longer cites this file: 09-06 LAB step 3 read "(`demos/SortLinesRuns.lean` computes that list from a copy of the program's pure part; `DECISIONS/open-09-06-run-output.md` asks for a recorded run of the program itself)". The parenthetical is gone; the step now says that the program prints the numbers of the list `{{fact 09-recursion-and-specs/demos/SortLinesRuns#run1 eval}}`, which `sortNumbers` returns, one per line without brackets or commas, and that a `#guard` in `examples/SortLines.lean` checks the same list. The request above stands; when it lands, the step quotes the recorded run with `{{output}}`.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Deferred, with an estimate.** A `run.toml` beside an example, built and run in a temporary Lake project by `dev facts --env`, recorded as `generated/out/…/<name>.run.txt`: about 60 lines. It lands with `--env` (§9.6, the CI workflows).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- **Deferred, later** (about 60 lines, with `./prove dev facts --env`, open-site-fixer-requests §13). Reason: program runs belong to the CI workflows that generate environment facts; not a Mastery blocker.
