---
id: 31-02-ex2
tier: core
minutes: 8
lesson: 31-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The length of a range

A binary search keeps two indices `lo` and `hi` of type `ℕ`, and its range length is `hi - lo`. A dashboard plots that length as a real number. Prove three facts about it. The proofs are blank.

1. `range_len_real` (GAP `g1`): when `lo ≤ hi`, the range length cast into `ℝ`, plus `lo`, is `hi`. The subtraction happens in `ℕ` and the equation in `ℝ`. One way: state the equation among natural numbers as a lemma of your own in the `helpers` region at the top of the file, prove it there, then carry it across in `g1`.
2. `range_len_needs_le` (GAP `g2`): without `lo ≤ hi` the equation is false for some indices. The statement begins with `¬`, so start with `intro h`; then pick a pair with `lo > hi`, apply `h` to it, and bring the resulting equation back to `ℕ`, where a tactic from chapter 07 can see that it is false.
3. `mid_le_hi_real` (GAP `g3`): the average of the two indices, `(lo + hi) / 2` rounded down in `ℕ`, is at most `hi` once cast into `ℝ`. Here the division happens in `ℕ`; a second helper lemma, stated in `ℕ`, works the same way.

The `helpers` region is optional: a lemma there is graded like the rest of your proof, and you may leave the region empty and use `have` inside the GAPs instead. The cast tactics of lesson 31-02 and `omega` are enough. This item does not accept Mathlib lemma names such as `Nat.cast_sub`: the grader refuses them here, so use the tactics. Two tempting first tries fail, and their messages are worth reading: `push_cast [h]` alone on `g1`, and `exact h`.

The last two theorems in the file are supplied. Each applies one of yours to a real range, to show that its hypothesis can hold.

The file is `math/chapters/31-numbers-and-casts/exercises/02-ex2-the-length-of-a-range/RangeLength.lean`.

Done when: `./prove check 31-02-ex2` prints "goal met: pass".
