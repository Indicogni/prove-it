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
# GuardedDivision
Warm-up for lesson 31-04: three proofs are worked for you, one for each tactic the lesson adds
that needs a guard or a side fact. Adapt each to a new statement. Real numbers and integers only;
nothing here says anything about the inputs the guards rule out.
-/
namespace GuardedDivision

/-- Worked: a nonzero real number divided by itself is `1`. -/
theorem div_self_guarded (x : ℝ) (hx : x ≠ 0) : x / x = 1 := by
  field_simp

/-- Worked: if `0 ≤ a ≤ b`, then `a * a ≤ b * b`. -/
theorem mul_self_le_of_le (a b : ℝ) (ha : 0 ≤ a) (hab : a ≤ b) : a * a ≤ b * b := by
  nlinarith

/-- Worked: an integer that is not negative is the cast of a natural number. -/
theorem nonneg_int_is_nat (n : ℤ) (hn : 0 ≤ n) : ∃ m : ℕ, (m : ℤ) = n := by
  lift n to ℕ using hn
  exact ⟨n, rfl⟩

/-- Dividing by a nonzero `b`, then multiplying by `b`, gives back `a`. -/
theorem div_mul_guarded (a b : ℝ) (hb : b ≠ 0) : a / b * b = a := by
  -- >>> GAP g1 (warm-up): clear the denominator, as div_self_guarded does.
  field_simp
  -- <<< GAP g1

/-- Two reciprocals added over a common denominator. -/
theorem sum_of_reciprocals (a b : ℝ) (ha : a ≠ 0) (hb : b ≠ 0) :
    1 / a + 1 / b = (a + b) / (a * b) := by
  -- >>> GAP g2 (warm-up): clear every denominator, then compare the two sides.
  field_simp
  ring
  -- <<< GAP g2

/-- If `0 ≤ a ≤ b`, then `a * b ≤ b * b`. -/
theorem mul_le_mul_self (a b : ℝ) (ha : 0 ≤ a) (hab : a ≤ b) : a * b ≤ b * b := by
  -- >>> GAP g3 (warm-up): an inequality between products, as in mul_self_le_of_le.
  nlinarith
  -- <<< GAP g3

/-- One more than an integer that is not negative is the cast of a natural number. -/
theorem nonneg_int_succ (n : ℤ) (hn : 0 ≤ n) : ∃ m : ℕ, (m : ℤ) = n + 1 := by
  -- >>> GAP g4 (warm-up): replace n by a natural number first, as nonneg_int_is_nat does.
  lift n to ℕ using hn
  exact ⟨n + 1, by push_cast; rfl⟩
  -- <<< GAP g4

/-- Witnesses: each theorem applied at values where its guards hold. -/
theorem div_self_guarded_witness : (2 : ℝ) / 2 = 1 :=
  div_self_guarded 2 (by norm_num)

theorem mul_self_le_of_le_witness : (1 : ℝ) * 1 ≤ 2 * 2 :=
  mul_self_le_of_le 1 2 (by norm_num) (by norm_num)

theorem nonneg_int_is_nat_witness : ∃ m : ℕ, (m : ℤ) = 3 :=
  nonneg_int_is_nat 3 (by norm_num)

theorem div_mul_guarded_witness : (3 : ℝ) / 2 * 2 = 3 :=
  div_mul_guarded 3 2 (by norm_num)

theorem sum_of_reciprocals_witness : 1 / (2 : ℝ) + 1 / 3 = (2 + 3) / (2 * 3) :=
  sum_of_reciprocals 2 3 (by norm_num) (by norm_num)

theorem mul_le_mul_self_witness : (1 : ℝ) * 2 ≤ 2 * 2 :=
  mul_le_mul_self 1 2 (by norm_num) (by norm_num)

theorem nonneg_int_succ_witness : ∃ m : ℕ, (m : ℤ) = 3 + 1 :=
  nonneg_int_succ 3 (by norm_num)

end GuardedDivision
