<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 22 paper item: why the peak loop is right

This part is graded by you, against "22-gate paper rubric" in
`chapters/22-hoare-triples/HINTS.md`. Write it after the file passes. Write your answers in your
own `NOTES.md` (`./prove notes 22`) or on paper, then open the rubric.

## 1. The invariant, in words

State the loop invariant your proof of `peak_correct` uses, in one or two plain sentences about
`i`, `m` and the batch, without Lean syntax. A reader who has never seen the file should be able
to check it by hand on `batch` after two passes of the loop.

## 2. The three obligations

Prove, in prose, the three things the loop rule asks for. Name each one by its case name in the
proof state.

- `start`: after the first assignment (`m` is cell 0, `i` is 1), on a batch with at least one
  timing, the invariant holds. Say where you use the precondition.
- `step`: if the invariant holds and `i` is inside the batch, then after one pass of the body it
  holds again. The body has a branch, so there are two cases; for each, say what happens to `m`
  and why every cell before the new `i` is still at most `m`, and why some cell before it still
  equals `m`.
- `finish`: if the invariant holds and `i` is not inside the batch, then `m` is the largest cell
  of the whole batch. Say which fact about `i` you need here, and where it came from.

## 3. The precondition

Run `peak` by hand on the empty batch, starting from any `i` and `m`. What is in `m` when the run
ends? Which locked theorem says that this `m` is not the peak of the empty batch? In two or three
sentences, say why the contract needs its precondition `0 < s.arr.length`, and why the
precondition `fun _ => False` would make the triple provable in one line, and worthless.
