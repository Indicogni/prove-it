-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.ZMod.Basic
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
/-- In `ZMod 3`, every cube plus twice the number is 0. -/
theorem cube_zmod_three : ∀ x : ZMod 3, x ^ 3 + 2 * x = 0 := by
  decide
-- <<< GAP helpers

/-- For every natural number `n`, 3 divides `n ^ 3 + 2 * n`, computed in `ℤ`. -/
theorem three_dvd_cube_add_two_mul (n : ℕ) : (3 : ℤ) ∣ (n : ℤ) ^ 3 + 2 * n := by
  -- >>> GAP g1 (mixed): prove it for every n.
  apply (ZMod.intCast_zmod_eq_zero_iff_dvd _ 3).mp
  push_cast
  exact cube_zmod_three n
  -- <<< GAP g1

end CubicDivisible
