<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11-01 "Fix the code" items: shipping the buggy definition, and the checks around it

Status: open question (engine owner: §1, §2; integrator: §3). Not blocking: each item has a workaround in place. Recorded 2026-12-01 by the lesson builder for 11-01.

## 1. A starter cannot ship a buggy definition inside a GAP

**Evidence.** The three practice items of 11-01 (`exercises/01-ex1-fix-the-backoff`, `01-ex2-spend-the-whole-balance`, `01-ex2m-the-triangle-off-by-one`) hand the learner someone else's code and a promise it breaks; the learner triages and fixes the definition (`learner_defs`). The starter is rebuilt from the solution (`Common/Gap.lean`, `placeholderBody`), so the definition's body in the starter is always `sorry -- GAP`; `./prove dev gen` refuses any other starter ("the starter differs from the challenge rebuilt from its solution"), and `-- @shipped` is refused outside review and AI items ("`-- @shipped` is for review and AI items only").

**What the items do now.** The buggy version is quoted in the doc comment above GAP `s1` and in the README; step 1 of each README asks the learner to type it into the gap, prove the promise, and read where `omega` stops. The walk on a scratch copy confirmed it: with the teammate's guard, `11-01-ex1` stops at an `omega` whose constraints describe delay 3 under a ceiling of 5.

**Request.** Allow `-- @shipped` in exercise items whose region is listed in `learner_defs`, so the starter can ship the buggy body with its `-- GAP` marker (the lint already requires one). The README step 1 would then go, and the first `./prove check` would show the stuck proof directly.

## 2. The vacuity guard and Nat-valued `learner_defs`

**Evidence.** `./prove dev vacuity 11-01-ex1 11-01-ex2 11-01-ex2m` prints, for each, "result type: NOT CAUGHT (the guard handles definitions whose result is `Prop`; `nextDelay` has `Nat`)".

**What the items do now.** The locked theorems pin each definition by hand, and the learner walk tried wrong definitions: a constant wait fails `nextDelay_doubles`; `spend` without the `if` fails `spend_refused`; `tri` with the base case changed to 1 fails `tri_zero` (and `le_tri`). `spend` and `tri` are fully determined by their locked theorems; `nextDelay` is not determined where doubling would pass the ceiling, which `EXPLAIN.md` says.

**Request.** For a `learner_defs` definition with a non-`Prop` result, try a constant (`0`) and the identity on the first argument where the types allow, and report which locked theorem rejects each.

## 3. Vocabulary for definitions that are programs

**Evidence.** Check 11 applies to every `learner_defs` body. Without a `vocabulary` key, `nextDelay` fails with "uses `Nat.decLe`, not in this exercise's vocabulary" and `ite`; `tri` with `Nat.casesOn`, `Nat.below`, `Nat.brecOn`, `Nat.succ`, `PProd`, `Unit`, `Unit.unit` (the structural recursion compiler's constants).

**What the items do now.** Each `check.toml` lists them: `["ite", "Nat.decLe", "Nat.decLt", "instDecidableNot"]` for `nextDelay` and `spend` (so an honest `if maxDelay < 2 * delay …` or `if ¬ …` passes), and the seven recursion constants for `tri`.

**Request.** Exempt the constants a structural recursion compiles to (`*.brecOn`, `*.below`, `*.casesOn`, `PProd`, `PUnit`, `Unit`) from check 11 automatically, as the logical core is.

## Restore table

| When | File | Now | Then |
|---|---|---|---|
| §1 lands | the three `.lean` starters and solutions, READMEs | buggy version in the doc comment; README step 1 "type it into the gap" | `-- @shipped` region holding the buggy body with `-- GAP` on its last line; drop README step 1 and the quotation |
| `DECISIONS/open-07-01-answers-reference.md` lands | `solutions/…/01-st-name-the-kind/ANSWERS.toml` | single strings, no `lesson` | `answer = ["a", "(a)"]` (and so on) with `lesson = "11-01"`; README may drop "without brackets" |
| §3 lands | `vocabulary` in `01-ex2m-the-triangle-off-by-one/check.toml` | seven recursion constants | drop them |
