<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-03 Witness report says "still contains `sorry`" after an elaboration error

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open (engine owner). Recorded 2026-12-01 by the chapter 03 fixer (round 1). Not blocking.

## Evidence

On a scratch copy of the course (`.prove-out/scratch/fix03/repo`), the reference of `03-03-ex1` with GAP g2 replaced by `h` (a type mismatch; the file contains no `sorry`), graded with `./prove --root .prove-out/scratch/fix03/repo check 03-03-ex1`:

```text
elaborated: 1 error (line 43: Type mismatch)
chapters/03-statements-are-types/exercises/03-ex1-fill-the-hole/FillTheHole.lean:43:2: error: Type mismatch
goal not met: expected pass, got an error in your file (type mismatch, see above)
  witnesses: the witness `even_sixteen_from_witness` (which shows the hypotheses can all hold at once) is not proved: `even_sixteen_from` (line 40) still contains `sorry`, and `even_sixteen_from_witness` uses it (line 40, FillTheHole.even_sixteen_from)
```

The same wording appears for `03-04-ex2m` when a value is written after `by` without `exact` (a parse error, no `sorry` in the file): "`three_links` (line 11) still contains `sorry`". The `sorry` is the one Lean inserts after the error; the learner never wrote one.

## What the chapter does now

Nothing in the chapter can change the message. The lessons tell learners to read the first error first (03-02 on the parse error after `by`; 03-04 on `ChainWrongOrder`).

## Request

When the theorem a witness uses did not elaborate (its `sorry` is the one Lean put in after an error), say so: for example "`even_sixteen_from` did not elaborate (see the error above), so its witness cannot be proved yet", in place of "still contains `sorry`". `tools/Grade/Witness.lean` already distinguishes `appendedErrorIn` for the course's own witnesses; the learner's theorem needs the same case.

## Note, 2026-12-01 (chapter 03 fixer, round 2)

Repro confirmed again on the current engine (scratch copy `.prove-out/scratch/fix03r2/repo`, `03-03-ex1` reference with GAP g2 replaced by `h`): the report still says "`even_sixteen_from` (line 40) still contains `sorry`". The same case is reported by reviewers for `03-02-ex1` and `03-04-ex2`. **Requested wording:** "not checked: `even_sixteen_from` has an error (see above)". No chapter edit; the chapter cannot change the message.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved (canonical).** When the theorem a witness (or a hidden check) uses has an error, the line reads "not checked: `fee_small` (line 23) has an error (see above), and `fee_small_witness` uses it" (`Grade.hasError`, `tools/Grade/Axioms.lean`; selftest row 234).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
