<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-07-01 The answers file of 07-01-st, until `--reference` grades protected answers

Status: resolved 2026-12-01 by the chapter 07 fixer (restore table applied, "Chapter 07 fixer resolution", below). Before: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner). Recorded 2026-12-01 by the lesson builder for 07-01. Same cause as `DECISIONS/open-07-gate-answers-reference.md`; this file records only what 07-01-st does about it. Not blocking.

## Evidence

`solutions/chapters/07-equality/exercises/01-st-what-the-left-side-computes-to/ANSWERS.toml` first gave `answer = ["0 + e.eval", "0 + Expr.eval e"]` and `lesson = "07-01"`. `./prove check 07-01-st --reference` then printed "starter state: no answer yet; write one for computes_to" (a list reads as empty), and with a string answer it printed "`computes_to.lesson` is not a field of an answer; keep `answer` only". Both make `check --all` report the item as not met.

## What the item does now

The protected file gives one string, `answer = "0 + e.eval"`, the form Lean prints and the `change` line accepted in `chapters/07-equality/demos/LeftSideAnswer.lean` (anchor `c1`; before round 1 it was `MulOneComputes.lean`, which also proved the item's statement), and no `lesson` key. `./prove check 07-01-st --reference` prints "goal met: every answer matches the protected answers (1 question)". The item README asks for the printed form (`e.eval`, a space on each side of `+`), so a learner who writes `0 + Expr.eval e` is told the answer is wrong although it denotes the same term.

## Restore when the request lands

| File | Now | Then |
|---|---|---|
| `solutions/…/01-st-what-the-left-side-computes-to/ANSWERS.toml` | `answer = "0 + e.eval"` | `answer = ["0 + e.eval", "0 + Expr.eval e", "0 + (e.eval)", "0 + (Expr.eval e)"]` and `lesson = "07-01"` |
| `chapters/…/01-st-what-the-left-side-computes-to/README.md` | "Write it as Lean prints it, with `e.eval` …" | may drop the spelling instruction |

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved** with the canonical open-12-06-requests §1: under `--reference` (and `check --all`) the learner's `ANSWERS.toml`/`VERDICTS.toml` is written from the protected file (each first answer; each verdict with an evidence command of its first accepted subcommand on its target) and graded against it, so lists and `lesson` keys are no longer read as the learner's (selftest rows 220, 221). Restore the list answers and `lesson` keys.

## Chapter 07 fixer resolution (2026-12-01)

**Resolved.** The restore table is applied. `solutions/chapters/07-equality/exercises/01-st-what-the-left-side-computes-to/ANSWERS.toml` gives `answer = ["0 + e.eval", "0 + Expr.eval e", "0 + (e.eval)", "0 + (Expr.eval e)"]` and `lesson = "07-01"` (its comment now cites `demos/LeftSideAnswer.lean`, anchor `c1`). The README no longer asks for Lean's printed spelling. `./prove check 07-01-st --reference`: "goal met: every answer matches the protected answers (1 question)". Learner walk on a scratch copy: `0 + Expr.eval e` meets the goal.
