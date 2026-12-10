<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-12-04 No generated output for `./prove mutate`

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner). Not blocking. It repeats `open-12-requests.md` §4 for the one command 12-04 needs. Recorded 2026-12-01 by the chapter 12 fixer (round 1).

**Evidence.** Lesson 12-04 must show what `./prove mutate <file> --spec S --impl I` reports. `generated/out/` has no mutate transcript, and a demo cannot carry a mutation check: a statement that a mutant survives makes the demo's outcome "not as expected", and the outcome grammar has no "survives" outcome (`open-12-gate-requests.md` §3). Only 12-review's starter output shows survivor lines, and it is not a generated file a lesson may quote.

**What the chapter does now.** 12-04 shows one systematic mutant as a before/after pair of code lines, the `if` branches swapped in `orderedInsert`, copied from the lab data the engine generates (`generated/labs/mutation-arena/12-honest-statements/InsertArena.json`, mutant `S2`), in `text` fences. The prose says what the report contains (each systematic mutant, its change, killed or not) without quoting its format, says that `./prove mutate` uses the file's `inputs` while `./prove check` uses the hidden list, and says that a clean report is not a pass, because systematic mutants are one-line slips and `(0, s)` is a hand mutant. The operator list in the lesson and in CONCEPTS now matches `tools/Prove/Mutation.lean` (§8.8 operators 1 to 7).

**Request.** A generated transcript of `./prove mutate` for a chapter file, for example a sidecar key `commands = ["mutate --spec weakSpec --impl toMinSec"]` on `examples/MinSecSpec.lean` that `./prove dev facts` renders into `generated/out/<key>.mutate.txt`, so 12-04 can quote it with `:::expected`.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Deferred, with an estimate.** A commands sidecar rendered to `generated/out/<key>.mutate.txt` by `dev facts`: about 40 lines; it lands with open-12-requests §4.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- **Deferred, later** (about 40 lines, with open-12-requests §4's command transcripts). Reason: the demo folders cover the lesson's cases; not a Mastery blocker.
