-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Zify
import Mathlib.Tactic.Qify
import Mathlib.Tactic.Lift
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NthRewrite

/-!
# TriangleNumbers
Mixed item for chapter 31: the sum `0 + 1 + ... + n`, defined by recursion, has a closed form.
Prove it twice, once in `ℕ` with no division and once in `ℚ` with an exact half. Natural and
rational numbers only; nothing here says how fast `sumTo` runs.
-/
namespace TriangleNumbers

/-- The sum `0 + 1 + ... + n`. -/
def sumTo : ℕ → ℕ
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

/-- Twice the sum up to `n` is `n * (n + 1)`. -/
theorem two_mul_sumTo (n : ℕ) : 2 * sumTo n = n * (n + 1) := by
  -- >>> GAP g1 (mixed): the closed form, doubled, in ℕ.
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [sumTo, Nat.mul_add, ih]
    ring
  -- <<< GAP g1

/-- The sum up to `n`, as a rational number, is `n * (n + 1) / 2`. -/
theorem sumTo_rat (n : ℕ) : (sumTo n : ℚ) = n * (n + 1) / 2 := by
  -- >>> GAP g2 (mixed): the closed form in ℚ.
  induction n with
  | zero => simp [sumTo]
  | succ k ih =>
    rw [sumTo]
    push_cast
    rw [ih]
    ring
  -- <<< GAP g2

end TriangleNumbers
