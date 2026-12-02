-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# NumbersWithoutNegatives
Core exercise for lesson 30-04. Subtraction on the integers `ℤ`, and on the natural numbers `ℕ`,
where `a - b` stops at `0` when `b` is larger. A lemma written for every additive group covers the
integers. The natural numbers have no negatives, so Lean finds no additive group for them, and
the natural-number facts need lemmas of their own. Each theorem is applied once at the end, to
show that its hypothesis can hold.
-/
namespace NumbersWithoutNegatives

/-- If the difference `a - b` of two integers is at least zero, then `b ≤ a`. -/
theorem int_gap (a b : ℤ) (h : 0 ≤ a - b) : b ≤ a := by
  -- >>> GAP g1 (core): turn `h` into the goal with one `exact` line.
  exact sub_nonneg.mp h
  -- <<< GAP g1

/-- If `b ≤ a` for natural numbers, `b` plus what is left after taking `b` from `a` is `a`. -/
theorem nat_gap_back (a b : ℕ) (h : b ≤ a) : b + (a - b) = a := by
  -- >>> GAP g2 (core): close the goal with one `exact` line, using `h`.
  exact Nat.add_sub_cancel' h
  -- <<< GAP g2

/-- For natural numbers, the difference `a - b` is at least zero, with no hypothesis at all. -/
theorem nat_gap_nonneg (a b : ℕ) : 0 ≤ a - b := by
  -- >>> GAP g3 (core): close the goal with one `exact` line.
  exact Nat.zero_le (a - b)
  -- <<< GAP g3

/-- `int_gap` applied to `0 ≤ 1 - 0`. -/
theorem int_gap_witness : (0 : ℤ) ≤ 1 :=
  int_gap 1 0 zero_le_one

/-- `nat_gap_back` applied to `0 ≤ 1`. -/
theorem nat_gap_back_witness : (0 : ℕ) + (1 - 0) = 1 :=
  nat_gap_back 1 0 zero_le_one

end NumbersWithoutNegatives
