<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 21 paper item: the bound nobody proved

This part is graded by you, against "21-gate paper rubric" in
`chapters/21-invariants-in-types/HINTS.md`. Write it after the file passes. Write your answers in
your own `NOTES.md` (`./prove notes 21`) or on paper, then open the rubric.

## 1. No run of the queue overflows

Claim: start from `BoundedQueue.empty cap` and apply any sequence of `push` and `pop`, keeping the
queue each one returns when it returns `some`. The queue you end with holds at most `cap` jobs.

Write a proof in plain prose, without Lean. A proof by induction on the number of operations
works, and so does a shorter argument. Whichever you choose, say exactly where each step gets its
bound from. In particular: when your `push` returns `some`, what did it have to supply to build
the new queue, and which fact in scope let it supply that? When your `pop` returns `some`, the
same question.

## 2. Why the gate has no theorem for it

The gate has `size_le`, but no theorem says "after any sequence of operations the queue fits",
and the grader runs no hidden check for an over-full queue. In three or four sentences, say why
none is needed. Name the moment at which the bound is checked, and by what (the kernel while it
checks the file, or the program while it runs). Then say what would change if `BoundedQueue` had
no `fits` field: which theorem would you have to add, and which of your definitions would it be
about?

## 3. What the type does not promise

Name two properties of a correct job queue that `BoundedQueue cap` does not enforce, and for each
say which theorem or hidden check of this gate covers it (or that none does). One of them should
be about order.
