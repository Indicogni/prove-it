-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# TwoErrors
Read-the-state item 30-05-st. A teammate wrote `sub_nonneg.mpr h` to show `0 ≤ a - b` for
natural numbers (`demos/NatSubHasNoGroup.lean`), and Lean refused it with two errors. Here the
statement is the one they meant, about the integers that `a` and `b` stand for.
-/
namespace TwoErrors

/-- For natural numbers with `b ≤ a`, the difference of `a` and `b` as integers is at least
zero. -/
theorem diff_nonneg_as_int (a b : ℕ) (h : b ≤ a) : 0 ≤ (a : ℤ) - (b : ℤ) := by
  -- >>> GAP g1 (read-state): show the integer difference is at least zero.
  exact sub_nonneg.mpr (Nat.cast_le.mpr h)
  -- <<< GAP g1

/-- `diff_nonneg_as_int` applied to `0 ≤ 1`. -/
theorem diff_nonneg_as_int_witness : (0 : ℤ) ≤ ((1 : ℕ) : ℤ) - ((0 : ℕ) : ℤ) :=
  diff_nonneg_as_int 1 0 (Nat.zero_le 1)

end TwoErrors
