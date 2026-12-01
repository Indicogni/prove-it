<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-07-01 The answers file of 07-01-st, until `--reference` grades protected answers

Status: open question (engine owner). Recorded 2026-12-01 by the lesson builder for 07-01. Same cause as `DECISIONS/open-07-gate-answers-reference.md`; this file records only what 07-01-st does about it. Not blocking.

## Evidence

`solutions/chapters/07-equality/exercises/01-st-what-the-left-side-computes-to/ANSWERS.toml` first gave `answer = ["0 + e.eval", "0 + Expr.eval e"]` and `lesson = "07-01"`. `./prove check 07-01-st --reference` then printed "starter state: no answer yet; write one for computes_to" (a list reads as empty), and with a string answer it printed "`computes_to.lesson` is not a field of an answer; keep `answer` only". Both make `check --all` report the item as not met.

## What the item does now

The protected file gives one string, `answer = "0 + e.eval"`, the form Lean prints and the `change` line accepted in `chapters/07-equality/demos/LeftSideAnswer.lean` (anchor `c1`; before round 1 it was `MulOneComputes.lean`, which also proved the item's statement), and no `lesson` key. `./prove check 07-01-st --reference` prints "goal met: every answer matches the protected answers (1 question)". The item README asks for the printed form (`e.eval`, a space on each side of `+`), so a learner who writes `0 + Expr.eval e` is told the answer is wrong although it denotes the same term.

## Restore when the request lands

| File | Now | Then |
|---|---|---|
| `solutions/…/01-st-what-the-left-side-computes-to/ANSWERS.toml` | `answer = "0 + e.eval"` | `answer = ["0 + e.eval", "0 + Expr.eval e", "0 + (e.eval)", "0 + (Expr.eval e)"]` and `lesson = "07-01"` |
| `chapters/…/01-st-what-the-left-side-computes-to/README.md` | "Write it as Lean prints it, with `e.eval` …" | may drop the spelling instruction |
