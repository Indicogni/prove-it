-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
/-!
# CubicDivisible
Mixed item 33-mx. Try a few values of `n ^ 3 + 2 * n`: 0, 3, 12, 33, 72. Every one is a multiple of
3. Prove that it always is. The statement takes a natural number `n` and reads the sum in `ℤ`.
-/
namespace CubicDivisible

-- >>> GAP helpers (mixed): lemmas of your own, if you want any, go here.
-- <<< GAP helpers

/-- For every natural number `n`, 3 divides `n ^ 3 + 2 * n`, computed in `ℤ`. -/
theorem three_dvd_cube_add_two_mul (n : ℕ) : (3 : ℤ) ∣ (n : ℤ) ^ 3 + 2 * n := by
  -- >>> GAP g1 (mixed): prove it for every n.
  norm_cast
  have h : n % 3 < 3 := Nat.mod_lt n (by norm_num)
  have hp := Nat.pow_mod n 3 3
  interval_cases hr : n % 3 <;> omega
  -- <<< GAP g1

end CubicDivisible
