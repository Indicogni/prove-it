---
id: 41-04-ex1
tier: warm-up
minutes: 5
lesson: 41-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Same value, same element

`SameValue.lean` supplies `NonZero`, the subtype `{n : Nat // n ≠ 0}`: each value is a pair of a number and a proof that the number is not 0. The statements are written; both proofs are yours, from a blank.

1. `same_point` (GAP `g1`): one number `a` with two proofs `h₁` and `h₂` gives one element. Lesson 41-04 says why the proofs cannot tell the pairs apart.
2. `val_ext` (GAP `g2`): two elements whose numbers are equal are equal.

If you need the number inside a pair, write `x.1` or `x.val`. Each witness below the theorems applies your theorem to proofs written in two different ways, so the hypotheses can hold.

The check will tell you that `same_point` never uses `h₂`. That is expected, and it is the point of the exercise.

File: `chapters/41-under-the-hood/exercises/04-ex1-same-value-same-element/SameValue.lean`

Done when: `./prove check 41-04-ex1` prints "goal met: pass".
