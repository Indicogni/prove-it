<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 22 twin paper item: why the lookup finds the first match

This part is graded by you, against "22-gate-twin paper rubric" in
`chapters/22-hoare-triples/HINTS.md`. Write it after the file passes. Write your answers in your
own `NOTES.md` (`./prove notes 22`) or on paper, then open the rubric.

## 1. The invariant, in words

State the loop invariant your proof of `findIdx_correct` uses, in one or two plain sentences
about `i`, the ID and the log, without Lean syntax. Check it by hand on `requestLog` and the ID 3
before the loop and after its one pass.

## 2. The three obligations

Prove, in prose, the three things the loop rule asks for. Name each one by its case name in the
proof state.

- `start`: after `i` is set to 0, the invariant holds, from any state. Say why nothing needs to
  be known about the log.
- `step`: if the invariant holds and the loop condition holds, then after `i` grows by one the
  invariant holds again. Say which half of the loop condition you use, and for what.
- `finish`: if the invariant holds and the loop condition fails, then `i` is the first match. The
  condition is "`i` is inside the log and the cell at `i` is not the ID"; say what its failure
  tells you when `i` is inside the log, and why that step is a proof by contradiction.

## 3. Sound is not enough

Lesson 22-04 calls a search sound when what it returns is right. Write the soundness-only
version of `IsFirstMatch` in words ("if `i` is inside the log, the cell at `i` is the ID", with or
without the bound on `i`). Name one wrong answer it accepts, and the locked theorem that rejects
that answer. Then name a one-line program, with no loop, that meets the soundness-only contract
on every log and never finds anything.
