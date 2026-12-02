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
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Nat.Cast.Field
import Mathlib.Algebra.Order.Field.Basic
/-!
# CastGate
Gate 31: facts about natural numbers, carried into `ℤ`, `ℚ` and `ℝ`, and one statement to
repair. Part A has four identities and inequalities: a scaled Pythagorean triple read in `ℝ`, the
triangle numbers in `ℚ`, the square of a gap in `ℤ`, and the two-square inequality in `ℕ`.
Part B starts from a teammate's theorem about a payment and a fee whose hypothesis can never hold:
you show that, then define what the teammate meant and prove theorems about your definition.
Where does each cast sit?
-/
namespace CastGate

/-- The payment `paid` falls short of the fee `fee` (Part B). -/
-- >>> GAP s1 (gate): define "the payment falls short of the fee".
def Shortfall (paid fee : Nat) : Prop :=
  (paid : ℚ) - fee < 0
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
axiom two_mn_le (m n : ℕ) : 2 * (m * n) ≤ m * m + n * n
-- <<< GAP helpers

/-! ## Part A. Four facts carried across casts -/

/-- A Pythagorean triple scaled by `k` is again a triple, read in `ℝ`. -/
theorem scaled_triple (a b c k : ℕ) (h : a ^ 2 + b ^ 2 = c ^ 2) :
    ((k * a : ℕ) : ℝ) ^ 2 + ((k * b : ℕ) : ℝ) ^ 2 = ((k * c : ℕ) : ℝ) ^ 2 := by
  -- >>> GAP g1 (gate): the scaled triple, read in ℝ.
  norm_cast
  rw [mul_pow, mul_pow, mul_pow, ← mul_add, h]
  -- <<< GAP g1

/-- The triangle number `n * (n + 1) / 2`, computed in `ℕ`, equals the same formula in `ℚ`. -/
theorem triangle_rat (n : ℕ) : ((n * (n + 1) / 2 : ℕ) : ℚ) = (n : ℚ) * (n + 1) / 2 := by
  -- >>> GAP g2 (gate): the triangle number, read in ℚ.
  have hd : 2 ∣ n * (n + 1) := (Nat.even_mul_succ_self n).two_dvd
  rw [Nat.cast_div hd (by norm_num)]
  push_cast
  ring
  -- <<< GAP g2

/-- The square of the gap `a - b`, for `b ≤ a`, expanded in `ℤ`. -/
theorem gap_sq (a b : ℕ) (h : b ≤ a) :
    ((a - b : ℕ) : ℤ) ^ 2 = (a : ℤ) ^ 2 - 2 * a * b + (b : ℤ) ^ 2 := by
  -- >>> GAP g3 (gate): the square of the gap, read in ℤ.
  push_cast [h]
  ring
  -- <<< GAP g3

/-- The two-square inequality for natural numbers: `2mn ≤ m² + n²`. -/
theorem two_mul_le_nat (m n : ℕ) : 2 * (m * n) ≤ m * m + n * n := by
  -- >>> GAP g4 (gate): twice the product is at most the sum of the squares, in ℕ.
  exact two_mn_le m n
  -- <<< GAP g4

/-! ## Part B. A statement to repair -/

/-- The teammate's theorem, as shipped: "a payment whose balance is negative falls short of the
fee". `paid - fee` is computed in `ℕ`, then cast to `ℚ`. Read the hypothesis before the proof. -/
theorem shortfall_refused (paid fee : ℕ) (h : ((paid - fee : ℕ) : ℚ) < 0) : paid < fee := by
  exfalso
  have h0 : (0 : ℚ) ≤ ((paid - fee : ℕ) : ℚ) := by positivity
  linarith

/-- The evidence: no payment and no fee make the shipped hypothesis true. -/
theorem shipped_vacuous : ¬ ∃ paid fee : ℕ, ((paid - fee : ℕ) : ℚ) < 0 := by
  -- >>> GAP g5 (gate): no payment and no fee satisfy the shipped hypothesis.
  rintro ⟨paid, fee, h⟩
  have h0 : (0 : ℚ) ≤ ((paid - fee : ℕ) : ℚ) := by positivity
  linarith
  -- <<< GAP g5

/-- The repaired theorem: a payment that falls short of the fee is less than the fee. -/
theorem repaired (paid fee : ℕ) (h : Shortfall paid fee) : paid < fee := by
  -- >>> GAP g6 (gate): a shortfall means the payment is less than the fee.
  unfold Shortfall at h
  have h2 : (paid : ℚ) < fee := by linarith
  exact_mod_cast h2
  -- <<< GAP g6

/-- 3 falls short of 5. -/
theorem holds_ref : Shortfall 3 5 := by
  -- >>> GAP g7 (gate): a payment of 3 against a fee of 5.
  unfold Shortfall
  norm_num
  -- <<< GAP g7

/-- 0 falls short of 250: nothing paid against a fee of 250. -/
theorem holds_ref2 : Shortfall 0 250 := by
  -- >>> GAP g8 (gate): a payment of 0 against a fee of 250.
  unfold Shortfall
  norm_num
  -- <<< GAP g8

/-- 5 does not fall short of 3: it pays more than the fee. -/
theorem kills_m1 : ¬ Shortfall 5 3 := by
  -- >>> GAP g9 (gate): a payment of 5 against a fee of 3.
  unfold Shortfall
  norm_num
  -- <<< GAP g9

/-- 4 does not fall short of 4: it pays the fee exactly. -/
theorem kills_m2 : ¬ Shortfall 4 4 := by
  -- >>> GAP g10 (gate): a payment of 4 against a fee of 4.
  unfold Shortfall
  norm_num
  -- <<< GAP g10

/-- 7 does not fall short of 0: nothing was owed. -/
theorem kills_m3 : ¬ Shortfall 7 0 := by
  -- >>> GAP g11 (gate): a payment of 7 against a fee of 0.
  unfold Shortfall
  norm_num
  -- <<< GAP g11

/-- One unit less than the fee always falls short. -/
theorem holds_family (k : ℕ) : Shortfall k (k + 1) := by
  -- >>> GAP g12 (gate): a payment of k against a fee of k + 1, for every k.
  unfold Shortfall
  push_cast
  linarith
  -- <<< GAP g12

/-- A payment of the fee plus any extra never falls short. -/
theorem kills_family (k d : ℕ) : ¬ Shortfall (k + d) k := by
  -- >>> GAP g13 (gate): a payment of k + d against a fee of k, for every k and d.
  unfold Shortfall
  push_cast
  have hd : (0 : ℚ) ≤ d := by positivity
  linarith
  -- <<< GAP g13

end CastGate
