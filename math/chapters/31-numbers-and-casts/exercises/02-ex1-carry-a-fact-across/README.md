---
id: 31-02-ex1
tier: warm-up
minutes: 5
lesson: 31-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Carry a fact across

The file supplies a model, `pythag_real`: a Pythagorean triple of natural numbers, `a ^ 2 + b ^ 2 = c ^ 2`, is still a triple once `a`, `b` and `c` are cast into `ℝ`. It is the Pythagorean triple from lesson 31-02, proved in one line by `exact_mod_cast h`, which brings the hypothesis and the goal to one form before it compares them. Read it, then fill the four GAPs.

1. `pythag_int` (GAP `g1`): the same triple, cast into `ℤ` instead of `ℝ`.
2. `pythag_nat` (GAP `g2`): the way back. The hypothesis is about the casts into `ℝ`, and the goal is about the natural numbers.
3. `sub_of_cast_add` (GAP `g3`): `h` says that the sum `a + b`, computed in `ℕ` and cast into `ℝ`, is the real number `x`; the goal solves for `a`, as `x - b`, among the reals.
4. `cast_sub_of_le` (GAP `g4`): when `b ≤ a`, the difference `a - b` computed in `ℕ` and cast into `ℝ` is the difference of the casts. Here `h` is not the goal in another type: it is the fact that a subtraction under a cast asks for.

Before you type, predict for each GAP: does the model's move need to change? Try `exact h` once on `g1` and read the message: it is the type mismatch of lesson 31-02's error. Try the model's `exact_mod_cast h` on `g3` and `g4` too, and read what it compares.

The last four theorems in the file are supplied. Each applies one of yours to small numbers, to show that its hypothesis can hold; they pass once your four proofs do.

The file is `math/chapters/31-numbers-and-casts/exercises/02-ex1-carry-a-fact-across/PythagCast.lean`.

Done when: `./prove check 31-02-ex1` prints "goal met: pass".
