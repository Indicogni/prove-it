-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SecondColumn
Lesson 34-05's worked proof: the sum `0 + 1 + … + n` of lesson 34-02, read as an entry of Pascal's
triangle. Column 2 of the triangle holds `(n + 1).choose 2`. Induction on `n`; in the step, which
rule of the triangle turns `(k + 2).choose 2` into something the hypothesis `ih` can meet? The file
proves an equation between natural numbers; it says nothing about the formula `n * (n + 1) / 2`.
-/
namespace SecondColumn

/-- The numbers `0` to `n` add up to `(n + 1).choose 2`, the number of two-element subsets of a
set with `n + 1` elements. -/
theorem sum_range_eq_choose_two (n : ℕ) :
    ∑ i ∈ Finset.range (n + 1), i = (n + 1).choose 2 := by
  induction n with -- @at p1
  | zero => rfl -- @at p2
  | succ k ih =>
    rw [Finset.sum_range_succ] -- @at p3
    rw [ih] -- @at p4
    rw [Nat.choose_succ_succ' (k + 1) 1] -- @at p5
    rw [Nat.choose_one_right] -- @at p6
    ring -- @at p7

end SecondColumn
