-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HalvingInverse
Lesson 24-01's math example. Halving undoes doubling: `2 * n / 2 = n` for every `n`. Does that
make halving one-to-one? What does it send odd numbers to?
-/
namespace HalvingInverse

/-- Doubling, the "encoder". -/
def double (n : Nat) : Nat := 2 * n

/-- Halving with `Nat` division, the "decoder". -/
def half (m : Nat) : Nat := m / 2

theorem half_double (n : Nat) : half (double n) = n := by
  unfold half double
  omega

#eval half 6 -- @at halfSix

#eval half 7 -- @at halfSeven

theorem half_seven_eq_half_six : half 7 = half 6 := by
  decide

end HalvingInverse
