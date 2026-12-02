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
# CastGateTwin
Gate 31, twin: facts about natural numbers, carried into `ℚ`, and one statement to repair. Part A
has four identities and inequalities: a Pythagorean triple scaled by a rational number, the number
of pairs among `n` things, the square of a gap, and the two-square inequality as "a product is at most the mean of
the squares". Part B starts from a teammate's theorem about a warehouse's stock whose hypothesis
can never hold: you show that, then define what the teammate meant and prove theorems about your
definition. Where does each cast sit, and what does each subtraction and division need before a
cast can pass through it?
-/
namespace CastGateTwin

/-- More units were sold than were in stock (Part B). -/
-- >>> GAP s1 (gate): define "more units were sold than were in stock".
def Oversold (stock sold : Nat) : Prop :=
  (stock : ℚ) - sold < 0
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
axiom mul_le_half (m n : ℕ) : ((m * n : ℕ) : ℚ) ≤ ((m * m + n * n : ℕ) : ℚ) / 2
-- <<< GAP helpers

/-! ## Part A. Four facts carried into `ℚ` -/

/-- A Pythagorean triple of natural numbers, scaled by any rational `q`, is a triple in `ℚ`. -/
theorem scaled_triple_rat (a b c : ℕ) (q : ℚ) (h : a ^ 2 + b ^ 2 = c ^ 2) :
    (q * a) ^ 2 + (q * b) ^ 2 = (q * c) ^ 2 := by
  -- >>> GAP g1 (gate): the scaled triple, read in ℚ.
  qify at h
  linear_combination (q * q) * h
  -- <<< GAP g1

/-- The number of pairs among `n` things, `n * (n - 1) / 2`, computed in `ℕ`, equals the same
formula computed in `ℚ`, for every `n`, 0 included. -/
theorem pairs_rat (n : ℕ) : ((n * (n - 1) / 2 : ℕ) : ℚ) = (n : ℚ) * ((n : ℚ) - 1) / 2 := by
  -- >>> GAP g2 (gate): the number of pairs, read in ℚ, for every n.
  rcases Nat.eq_zero_or_pos n with hn | hn
  · rw [hn]
    norm_num
  · have hd : 2 ∣ n * (n - 1) := (Nat.even_mul_pred_self n).two_dvd
    have h1 : 1 ≤ n := hn
    rw [Nat.cast_div hd (by norm_num)]
    push_cast [h1]
    ring
  -- <<< GAP g2

/-- The square of the gap `a - b`, for `b ≤ a`, expanded in `ℚ`. -/
theorem gap_sq_rat (a b : ℕ) (h : b ≤ a) :
    ((a - b : ℕ) : ℚ) ^ 2 = (a : ℚ) ^ 2 - 2 * a * b + (b : ℚ) ^ 2 := by
  -- >>> GAP g3 (gate): the square of the gap, read in ℚ.
  push_cast [h]
  ring
  -- <<< GAP g3

/-- The two-square inequality for natural numbers, read in `ℚ`: a product is at most the mean of the two squares. -/
theorem amgm_rat (m n : ℕ) : ((m * n : ℕ) : ℚ) ≤ ((m * m + n * n : ℕ) : ℚ) / 2 := by
  -- >>> GAP g4 (gate): a product is at most the mean of the two squares, in ℚ.
  exact mul_le_half m n
  -- <<< GAP g4

/-! ## Part B. A statement to repair -/

/-- The teammate's theorem, as shipped: "if the remaining stock is negative, more units were sold
than were in stock". `stock - sold` is computed in `ℕ`, then cast to `ℚ`. Read the hypothesis
before the proof. -/
theorem stock_short (stock sold : ℕ) (h : ((stock - sold : ℕ) : ℚ) < 0) : stock < sold := by
  exfalso
  have h0 : (0 : ℚ) ≤ ((stock - sold : ℕ) : ℚ) := by positivity
  linarith

/-- The evidence: no stock and no sale make the shipped hypothesis true. -/
theorem stock_vacuous : ¬ ∃ stock sold : ℕ, ((stock - sold : ℕ) : ℚ) < 0 := by
  -- >>> GAP g5 (gate): no stock and no sale satisfy the shipped hypothesis.
  rintro ⟨stock, sold, h⟩
  have h0 : (0 : ℚ) ≤ ((stock - sold : ℕ) : ℚ) := by positivity
  linarith
  -- <<< GAP g5

/-- The repaired theorem: when more units were sold than were in stock, the stock is less than
the sales. -/
theorem stock_repaired (stock sold : ℕ) (h : Oversold stock sold) : stock < sold := by
  -- >>> GAP g6 (gate): oversold means the stock is less than the sales.
  unfold Oversold at h
  have h2 : (stock : ℚ) < sold := by linarith
  exact_mod_cast h2
  -- <<< GAP g6

/-- 9 sold from a stock of 7 is oversold. -/
theorem holds_ref : Oversold 7 9 := by
  -- >>> GAP g7 (gate): a stock of 7 and 9 sold.
  unfold Oversold
  norm_num
  -- <<< GAP g7

/-- 40 sold from an empty stock is oversold. -/
theorem holds_ref2 : Oversold 0 40 := by
  -- >>> GAP g8 (gate): a stock of 0 and 40 sold.
  unfold Oversold
  norm_num
  -- <<< GAP g8

/-- 7 sold from a stock of 9 is not oversold. -/
theorem kills_m1 : ¬ Oversold 9 7 := by
  -- >>> GAP g9 (gate): a stock of 9 and 7 sold.
  unfold Oversold
  norm_num
  -- <<< GAP g9

/-- 6 sold from a stock of 6 is not oversold: the shelf is empty, not short. -/
theorem kills_m2 : ¬ Oversold 6 6 := by
  -- >>> GAP g10 (gate): a stock of 6 and 6 sold.
  unfold Oversold
  norm_num
  -- <<< GAP g10

/-- Nothing sold from a stock of 5 is not oversold. -/
theorem kills_m3 : ¬ Oversold 5 0 := by
  -- >>> GAP g11 (gate): a stock of 5 and nothing sold.
  unfold Oversold
  norm_num
  -- <<< GAP g11

/-- Selling more than twice the stock is always oversold. -/
theorem holds_family (k : ℕ) : Oversold k (2 * k + 1) := by
  -- >>> GAP g12 (gate): a stock of k and 2 * k + 1 sold, for every k.
  unfold Oversold
  push_cast
  linarith
  -- <<< GAP g12

/-- Selling at most the stock is never oversold. -/
theorem kills_family (k d : ℕ) : ¬ Oversold (k + d) k := by
  -- >>> GAP g13 (gate): a stock of k + d and k sold, for every k and d.
  unfold Oversold
  push_cast
  have hd : (0 : ℚ) ≤ d := by positivity
  linarith
  -- <<< GAP g13

end CastGateTwin
