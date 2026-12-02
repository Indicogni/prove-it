<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-10 `--reference` grades a protected `ANSWERS.toml` as if it were the learner's

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); restore table applied 2026-12-01 by the chapter 10 fixer (round 3, below); no open request. Not blocking: Gate 10 and its twin ship their protected
answers without the `lesson` field and with a single string, and `--reference` passes. Recorded
2026-12-01 by the chapter 10 gate builder. The chapter does not edit `tools/`.

## Evidence

`tools/Prove/Check.lean`, `checkItem`: with `--reference`, `learnerAnswers := answers`, so
`gradeAnswers` reads the protected file in the learner's role. Two consequences:

1. The `lesson` field of a protected table is refused as a learner field. On the engine's own
   planted item:

   ```text
   ./prove --root tools/selftest/course check 05-06-ex3 --reference
   05-06-ex3  ANSWERS.toml  (split_step, goals_after_intro)
   goal not met: expected pass, got 3 failed checks
     syntax-lints: `split_step.lesson` is not a field of an answer; keep `answer` only
     markers: `split_step` has no answer yet
     syntax-lints: `goals_after_intro.lesson` is not a field of an answer; keep `answer` only
   ```

2. A protected `answer` given as a list of accepted strings (`answer = ["b", "B"]`) reads as an
   empty learner answer (`strOf?` on an array), so the whole file counts as "starter state: no
   answer yet". Seen on a scratch copy of Gate 10 (`.prove-out/scratch/ch10-gate`, deleted).

So `./prove check --all` (which grades every protected solution) would fail every answers item
that uses `lesson` or a list.

## What the chapter does now

`solutions/chapters/10-automation/gate/ANSWERS.toml` and `…/gate/twin/ANSWERS.toml` hold one
table each, `[residue]`, with `answer = "b"` (gate) and `answer = "d"` (twin) and no `lesson`.
A wrong letter is reported as "`residue`: `c` is not the answer; look at the proof state again",
with no remediation lesson. The gate README names lesson 10-05 for Part C, and hint 2 points there.
Only the lower-case letter is accepted.

## Request

With `--reference`, grade the protected `ANSWERS.toml` (and `VERDICTS.toml`) against itself as a
self-consistency check: every table has a non-empty `answer` (string or list), and only the
fields `answer` and `lesson` occur.

## Restore table (chapter 10 applies it when this lands)

| File | Change |
|---|---|
| `solutions/chapters/10-automation/gate/ANSWERS.toml` | `answer = ["b", "B"]`, add `lesson = "10-05"`, drop the comment line about this file |
| `solutions/chapters/10-automation/gate/twin/ANSWERS.toml` | `answer = ["d", "D"]`, add `lesson = "10-05"`, drop the comment line about this file |
| `chapters/10-automation/gate/README.md`, `gate/twin/README.md` | Part C: "the letter" instead of "the lower-case letter" |

## Fixer round 1 (2026-12-01)

Still open. `--reference` on the five read-the-state items and on Gate 10 Part C (and the twin's) still reports "starter state: no answer yet". The fixer walked them on a scratch copy instead, with the first accepted answer of each protected `ANSWERS.toml` as the learner's answer: each item, and Part C of the gate and the twin, printed "goal met: every answer matches the protected answers" (verdicts in `AUDIT-LOG/10.md`, fixer round 1). 10-04-st gained its `EXPLAIN.md`. Part C's protected answers still have no `lesson` field.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved** with the canonical open-12-06-requests §1: under `--reference` (and `check --all`) the learner's `ANSWERS.toml`/`VERDICTS.toml` is written from the protected file (each first answer; each verdict with an evidence command of its first accepted subcommand on its target) and graded against it, so lists and `lesson` keys are no longer read as the learner's (selftest rows 220, 221).

## Chapter fixer round 3 (2026-12-01): restore table applied

- `solutions/chapters/10-automation/gate/ANSWERS.toml`: `answer = ["b", "B"]`, `lesson = "10-05"`, the comment line about this file dropped; the twin's: `answer = ["d", "D"]`, `lesson = "10-05"`, same.
- Both READMEs, Part C: "Write the letter between the quotes".
- Verdicts: `./prove check --gate 10 --reference` and `--twin --reference` print "goal met: every answer matches the protected answers (1 question)". On a scratch copy with the reference proof: `B` (gate) and `D` (twin) are accepted; `c` (gate) prints "`residue`: `c` is not the answer; look at the proof state again" with "revisit 10-05", and `a` (twin) the same.
