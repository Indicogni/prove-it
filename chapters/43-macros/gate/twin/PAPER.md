<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 43 twin paper item: one time after another

This part is graded by you, against "43-gate-twin paper rubric" in `chapters/43-macros/HINTS.md`.
Write it after the file passes. Write your answers in your own `NOTES.md` (`./prove notes 43`) or
on paper, then open the rubric. Write in sentences, for a reader who can read a clock but has
never seen Lean.

## 1. The proof

Prove in prose: if clock time `a` comes before `b`, and `b` comes before `c`, then `a` comes
before `c`. "Comes before" means an earlier hour, or the same hour and an earlier minute.

Each hypothesis is an "or", so the proof has cases. Say how many, name each one, and say in each
which of the two ways `a` comes before `c`. Then say whether the proof needs minutes to stay
below 60.

## 2. How the statement is read

The hypotheses together can be written `a ≺ b ∧ b ≺ c`. In two sentences: how does Lean group
that text with your notation, and what would go wrong if the right-hand side of `≺` were read
at level 0 instead of 51?
