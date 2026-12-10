<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-33-01 `split` on the mastery-math path, a lab candidate that stops the worker, and the chapter's lab list

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator: §1, **blocking**, escalated by the chapter 33 fixer, round 1, 2026-12-02, kept blocking in round 2 (§3 applied 2026-12-02); engine owner: §2, §4). Recorded 2026-12-02 by the 33-01 lesson builder. §1 is **blocking** for the definition of done (§16.2) in the narrow sense that the lesson introduces `split` while the 33-01 Core's reference cannot use it; the chapter ships the workaround below meanwhile.

## 1. Integrator: the math `split` row must name `mastery-math`

**Evidence.** `PROVE_MATH_JOBS=1 ./prove check 33-01-ex2 --reference` with the reference written as the lesson teaches it (`unfold quotientIfDivides`, `split`, `· rfl`, `· next hne => exact absurd (Nat.mod_eq_zero_of_dvd h) hne`):

```text
policy: `split` is introduced in 09-01, 09-03, 33-01, which the mastery-math path through lesson 33-01 does not include, so it cannot be used here; split the `if` yourself with `by_cases h : c` (`c` its condition), then close each case with `simp [f, h]` (`f` the function that holds the `if`) (line 25, WitnessFunction.quotientIfDivides_of_dvd)
```

The math row in `generated/schedule.tactics.json` (key `split`, package `math`) introduces `split` at 33-01 with `"paths": ["math-express"]`. `mastery-math` starts with `path_choice: ["math", "math-express"]`, and `Course.expand` (`tools/Prove/Course.lean`) keeps the name `mastery-math` for both variants, so a `paths: ["math-express"]` introduction does not apply to the variant that runs through math-express and skips 09. Scratch check: with `generated/tactics.math.json`'s `split-math` entry set to `introducedBy: [{path: math-express, lesson: 33-01}, {path: mastery-math, lesson: 33-01}]` on a scratch copy (`.prove-out/scratch/33-01/course`), the same reference passes: "goal met: pass … tactics within the 33-01 policy".

**What the chapter does now.** The lesson introduces `split` and uses it in `examples/QuotientWitness.lean` (examples are not policed). The protected solution of `33-01-ex2` splits with `by_cases hmod : n % d = 0` and `simp [hmod]`, which pass on every path. The lesson's PRACTICE, `HINTS.md` (33-01-ex2 hints 2 and 3) and the solution's `EXPLAIN.md` say that the grader refuses `split` there until this row lands and that `by_cases` works as well.

**Request.** Add `"mastery-math"` to the `paths` of the math `split` row (and regenerate `generated/tactics.math.json` with `./prove dev tactics`). The 33-02 rows for `termination_by` and `decreasing_by` (math-express only, per `open-33-requests.md` §1) have the same shape and probably need the same addition; the 33-02 builder should check.

**Restore once it lands.**

| File | Now | Then |
|---|---|---|
| `math/solutions/chapters/33-number-theory/exercises/01-ex2-the-witness-function/WitnessFunction.lean` | `by_cases hmod : n % d = 0` / `· simp [hmod]` / `· exact absurd (Nat.mod_eq_zero_of_dvd h) hmod` | `split` / `· rfl` / `· next hne =>` / `exact absurd (Nat.mod_eq_zero_of_dvd h) hne` |
| `math/chapters/33-number-theory/lessons/01-divisibility-is-an-existential.md` PRACTICE | the sentence "Until a schedule entry for this path lands, …" | delete it |
| `math/chapters/33-number-theory/HINTS.md` 33-01-ex2 hint 3 | `by_cases hmod : n % d = 0` … `simp [hmod]` | `split`, then `rfl` in the first goal |
| `math/solutions/…/01-ex2-the-witness-function/EXPLAIN.md` | the sentence naming this file | delete it |

Then rerun `PROVE_MATH_JOBS=1 ./prove check 33-01-ex2 --reference`, and append "Chapter applied" here and a line to `AUDIT-LOG/33.md`.

## 2. Engine owner: `./prove dev labs` stops on a candidate that reaches the recursion limit

**Evidence.** A Tactic Predictor model with `decide` as a candidate at a goal `¬ Nat.Prime 30031` (anchor `t2` of `math/chapters/33-number-theory/examples/DvdTerritory.lean`):

```text
problem: math/chapters/33-number-theory/examples/DvdTerritory.lean: the worker failed: prove-worker: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
```

The whole model then writes no data. The same `decide` in a file is an ordinary error (`demos/DecideLimits.lean` pins it under `#guard_msgs`), so the worker's candidate runner lets the `maxRecDepth` exception escape instead of recording it as the candidate's error.

**What the chapter does now.** The model (`labs/models/tactic-predictor/33-number-theory/examples/DvdTerritory.json`) offers `norm_num`, `omega` and `exact ⟨509, by norm_num⟩` at `t2`, without `decide`. REASON shows `decide`'s failure on that goal from `demos/DecideLimits.lean`.

**Request.** Catch the recursion-limit exception per candidate (as for any other elaboration error), record it with result `error` and its message, and go on with the next candidate. Then the model adds `decide` back as the first candidate at `t2`.

## 3. Integrator: chapter 33's lab list

`math/chapters/33-number-theory/chapter.json` has `"labs": []`. Lesson 33-01 embeds the Tactic Predictor in territory mode (`lab: tactic-predictor`, `lab_model: 33-number-theory/examples/DvdTerritory`). **Request:** add `"Tactic Predictor (territory mode)"` to `labs`, as chapter 10 lists it (plus whatever the other 33 lessons use).

## Chapter applied (chapter 33 integrator, 2026-12-02)

- **§3 applied.** `chapter.json` `labs` is `["Tactic Predictor (territory mode)", "Proof Theater"]` (33-01 embeds the Tactic Predictor; 33-02 to 33-05 embed Proof Theater).
- **§1 not applied.** The math `split` row (`generated/schedule.tactics.json`, then `./prove dev tactics`) is global schedule data, outside this chapter's files. It may also be an engine question rather than a data one: a `paths: ["math-express"]` introduction arguably should hold on `mastery-math` when that path runs through math-express (`Course.expand` keeps the name `mastery-math`). The `by_cases` workaround stands; `PROVE_MATH_JOBS=1 ./prove check math/chapters/33-number-theory --reference` passes 33-01-ex2 ("tactics within the 33-01 policy"). Still blocking in the narrow sense of §1.

## Fixer round 1 (chapter 33 fixer, 2026-12-02): §1 escalated as blocking; learner text no longer names the refusal

**Escalation.** §1 is **blocking**: the lesson introduces `split`, and the Core cannot accept it on mastery-math. The review found that lesson PRACTICE explained this in course-internal terms ("one course path … a fix is on file"), the README said "split on the condition", and HINTS hint 1 offered `split`, so README, hints and lesson disagreed.

**What the chapter does now.** README, HINTS hint 1 and 2, and PRACTICE all say the same, in plain words: "This Core is written for `by_cases` on the `if`'s condition, `n % d = 0`, the route the hints follow." No learner text names a path, a refusal or a pending fix. `split` stays in `introduces` and in the worked example (`examples/QuotientWitness.lean`, now `split at h`, `case isFalse => contradiction`, `case isTrue hmod =>` with `cases h` and two typed `have` lines). The solution's `EXPLAIN.md` names this file in one clause.

**Restore lines once the row lands** (replace the table above):

| File | Now | Then |
|---|---|---|
| `math/solutions/…/01-ex2-the-witness-function/WitnessFunction.lean` | `by_cases hmod : n % d = 0` / `· simp [hmod]` / `· exact absurd (Nat.mod_eq_zero_of_dvd h) hmod` | optionally `split` / `· rfl` / `· next hne => exact absurd (Nat.mod_eq_zero_of_dvd h) hne` |
| `exercises/01-ex2-the-witness-function/README.md` step 1, `HINTS.md` 33-01-ex2 hints 1 and 2, lesson 33-01 PRACTICE | "This Core is written for `by_cases` on the `if`'s condition … the route the hints follow" | "Split on the `if`: `split` as in the lesson, or `by_cases` on its condition" |
| `math/solutions/…/01-ex2-the-witness-function/EXPLAIN.md` | the clause naming this file | delete it |

Then rerun `PROVE_MATH_JOBS=1 ./prove check 33-01-ex2 --reference`, and append "Chapter applied" here and a line to `AUDIT-LOG/33.md`.

## Fixer round 2 (chapter 33 fixer, 2026-12-02): §1 still blocking; the learner is now told plainly

**Why the round-1 text was not enough.** PRACTICE, the README and HINTS said only "written for `by_cases` … the route the hints follow"; none said that `split`, which the lesson teaches, is refused here. A learner who follows the worked example meets the message in §1 with no warning. The solution's `EXPLAIN.md` named a path and this file, internal text in a learner-facing note.

**What the chapter does now.** Lesson 33-01 PRACTICE, the 01-ex2 README step 1 and HINTS 33-01-ex2 hint 1 say: "The checker for this item does not accept `split` yet, although the worked example uses it. Split on the condition with `by_cases hmod : n % d = 0` instead; it reaches the same two goals." REASON now teaches that route too: after the `split at h` walk, `quotientIfDivides_some_or_none` (in `examples/QuotientWitness.lean`) splits with `by_cases` and shows the goal before and after `simp [hmod]`. `EXPLAIN.md` says only "The lesson's `split` reaches the same two goals", and names the one-line `simp [quotientIfDivides, Nat.mod_eq_zero_of_dvd h]` route, which passes. Re-measured on a scratch copy: the `split` reference still gets the §1 message.

**Restore lines once the row lands** (these replace the two tables above):

| File | Now | Then |
|---|---|---|
| lesson 33-01 PRACTICE | "The checker for this item does not accept `split` yet, although the worked example uses it. Split on the condition with `by_cases hmod : n % d = 0` instead, as `quotientIfDivides_some_or_none` does; it reaches the same two goals." | "Split on the `if`: `split` as in the worked example, or `by_cases` on its condition, as `quotientIfDivides_some_or_none` does." |
| `exercises/01-ex2-the-witness-function/README.md` step 1 | "The checker for this item does not accept `split` yet, … it reaches the same two goals, …" | "Split on the `if`, with `split` as the lesson does or with `by_cases hmod : n % d = 0`: …" |
| `HINTS.md` 33-01-ex2 hint 1 | the same two sentences | delete them |
| `math/solutions/…/01-ex2-the-witness-function/WitnessFunction.lean` | `by_cases hmod : n % d = 0` / `· simp [hmod]` / `· exact absurd (Nat.mod_eq_zero_of_dvd h) hmod` | optionally `split` / `· rfl` / `· next hne => exact absurd (Nat.mod_eq_zero_of_dvd h) hne` |

Then rerun `PROVE_MATH_JOBS=1 ./prove check 33-01-ex2 --reference` and the `split` route on a scratch copy, and append "Chapter applied" here and a line to `AUDIT-LOG/33.md`.

## 4. Engine owner: learner-facing policy messages

**Evidence.** Two refusals from the same intersection-of-paths policy, measured on a scratch copy (fixer round 2). 33-01-ex2 with the lesson's `split`:

```text
policy: `split` is introduced in 09-01, 09-03, 33-01, which the mastery-math path through lesson 33-01 does not include, so it cannot be used here; split the `if` yourself with `by_cases h : c` (`c` its condition), then close each case with `simp [f, h]` (`f` the function that holds the `if`) (line 25, WitnessFunction.quotientIfDivides_of_dvd)
```

The message contradicts itself (it lists 33-01, the lesson being graded, as an introducing lesson, then says the path through 33-01 does not include it) and names a path the learner may not be on. 33-04-ex2 with `simpa using h2.mp h`:

```text
policy: `simpa using h2.mp h` is introduced in 10-05, which the mastery-math and math-express paths through lesson 33-04 do not include, so it cannot be used here; simplify first with `simp [...] at h ⊢`, then close the goal with `exact h` (line 30, FourthPowers.pow_four_mod_five)
```

A learner on Core and then Mathematics did lesson 10-05, and is refused by naming two paths that are not theirs.

**What the chapter does now.** Grader messages belong to the engine, and the chapter may not edit `tools/`. The plain sentences of the round-2 section above cover the `split` case in the chapter's text; `simpa` is not on any route the chapter teaches.

**Request.** Phrase the refusal without path names ("`split` is not available in this item yet; …"), or grade against the learner's chosen path (`./prove path`), and never list the lesson being graded as an introducing lesson in a refusal.

## Integrator, branch fixes (2026-12-02)

§1 resolved: the math `split` row names `mastery-math` beside `math-express`, and so do the 33-02 `termination_by`/`decreasing_by` entries (the generated construct registry now honours `also_introduced_in`, which it dropped before). `scripts/ci/split-check.mjs` now fails any `paths` list that names a path another path runs through (`math`, `math-express` inside `mastery-math`) without the outer one. Restore table applied: the solution of 33-01-ex2 uses `split`, the PRACTICE sentence and the 33-01-ex2 README sentence are gone, hints 1 and 3 and EXPLAIN describe `split`. `./prove check 33-01-ex2 --reference`: "goal met: pass … tactics within the 33-01 policy" (and `search = true` dropped). §4 follows from §1 for these two cases. Chapter applied.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §2 done (`dev labs` records a recursion-limit exception as the candidate's error). §4 **resolved 2026-12-08** (`Grade.notYet`): a refusal never names the lesson being graded as an introducing lesson, and the case where the item's own lesson is the only introduction reads "is introduced in this lesson on some paths only, not on every path through lesson NN-LL"; the path names were already dropped. The Mastery `closure` now also places 02-06 on `mastery-math` through math-express (`Course.closeRequires`).
