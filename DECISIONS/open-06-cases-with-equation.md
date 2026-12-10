<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-06 Check 12 does not see the `h :` of `cases h : e`

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine). Not blocking: the chapter no longer uses the form. Recorded 2026-12-01 by the chapter 06 fixer (round 1).

## Evidence

- `generated/schedule.tactics.json` introduces `cases` with an equation (`cases h : e`, and the same for `rcases` and `match h : e`) at lesson 40-02.
- The round-1 Stretch `06-05-ex3` (solution `solutions/chapters/06-quantifiers/exercises/05-ex3-a-list-and-its-maximum/ListMaximum.lean`, before this round) used `cases h : xs.max? with`. On a scratch copy with the chapter's construct rows simulated, `./prove check 06-05-ex3 --reference` printed "goal met: pass … tactics within the 06-05 policy": the policy accepted a form scheduled 34 chapters later, because it classified the step as plain `cases` (05-02).

## What the chapter does now

The Stretch splits with `rcases Option.eq_none_or_eq_some xs.max? with h | ⟨m, h⟩` (05-02 and 06-03 forms, plus one 06-05 constant), so no out-of-budget form remains.

## Request

Have check 12 (`Grade.checkPolicy`) recognise the equation-binding forms `cases h : e`, `rcases h : e with …` and `match h : e with` as the 40-02 form, so an item at an earlier lesson that uses them is refused with the usual "not available yet" message.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved.** The worker reads `cases h : e` as its own form (the shape item `(h : e)`), and the registry entry `cases-eq` (key `cases (h : e)`, 40-02) is the only one that admits it; before 40-02 the line reads "this option is not available yet: `(h : e)` in `cases h : …`" (selftest row 228). `rcases h : e` and the term `match h : e` are not covered yet (about 10 lines).

## Round 3 (2026-12-02, chapter 21 fixer, ruling 0007 #5)

- The two forms the engine owner left open are covered. `rcases h : e` needed no worker change: its targets are `elimTarget` nodes, so the worker already read the `h :` as the config item `(h : e)`; the new registry entry `rcases-eq` (key `rcases (h : e)`) admits it. The term `match h : e with` is recorded by the worker as the kind `Lean.Parser.Term.matchDiscr (h : e)` (a discriminant with a binder; the plain discriminant stays structural), and check 12 judges it with the `cases-eq` entry (`Grade.termFormTactic`); before its lesson the line reads "`h :` in `match h : e` is not available yet …". Selftest rows 284 and 285.
- Both forms, and `cases h : e`, are now introduced in 21-01 on the software paths and stay at 40-02 on `mastery-math` (ruling 0007 #5).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
