---
id: 30-01-ex2
tier: core
minutes: 8
lesson: 30-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Negations pushed inward

Two statements about real numbers, `ℝ` (read "R"), each with a negation to deal with first. Write both proofs from a blank GAP.

1. `no_smallest_positive` (GAP `g1`): there is no smallest positive real number. The statement starts with `¬ ∃`. Move the negation inward with `push Not` and read the goal it leaves before you write anything else. Then, for each positive `ε` (read "epsilon"), name a positive number below it with `use`.
2. `nonpos_of_le_all_pos` (GAP `g2`): a real number `x` that is at most every positive number is at most zero. Argue by contradiction with `by_contra`, read the new hypothesis, turn it into a plain inequality with `push Not at`, as the lesson's `pos_of_not_nonpos` does. Then apply `h` to a positive number below `x`: what it gives contradicts the fact that this number is below `x`.

The check requires `push Not` and `use` in the first proof, and `by_contra` and `push Not` in the second. Both proofs need two facts about `ε / 2`: it is positive when `ε` is, and it is below `ε`. Their cards are in `math/chapters/30-meeting-mathlib/demos/SetupCards.lean`. While you work, `exact?` may find them for you; the finished file must name them, because the search tactics are refused in the check. The same file has the card of `not_lt`, the iff between "not below" and "at least", for the last step of the second proof.

The last theorem, `nonpos_of_le_all_pos_witness`, is supplied. It applies `nonpos_of_le_all_pos` at `x = 0`, to show that the hypothesis can hold; it passes once your second proof does.

The file is `math/chapters/30-meeting-mathlib/exercises/01-ex2-negations-pushed-inward/PushedNegations.lean`.

Done when: `./prove check 30-01-ex2` prints "goal met: pass".
