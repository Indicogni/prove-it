-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# LemmaHuntTwin
Gate 30 twin: eight more goals about real and natural numbers, each proved in Mathlib already.
Five goals close with one line: `exact` and the lemma applied to the hypotheses, or, for the last
goal, one `rw`. Three goals are written in a shape on which `exact?` finds nothing: restate each
with one `rw [...]`, then close it with one `exact`. Search tactics help while you work; the answer you leave in
the file names the lemma.
-/
namespace LemmaHuntTwin

axiom quotient_pos_fact (a b : ℝ) (ha : 0 < a) (hb : 0 < b) : 0 < a / b

/-- The quotient of two positive real numbers is positive. -/
theorem quotient_positive (a b : ℝ) (ha : 0 < a) (hb : 0 < b) : 0 < a / b := by
  -- >>> GAP g1 (gate): one `exact` with a Mathlib lemma.
  exact quotient_pos_fact a b ha hb
  -- <<< GAP g1

/-- The triangle inequality for a real number `x` and the square of a count `m`, with the square
on the left computed in `ℕ` and then read as a real number. -/
theorem triangle_with_square (m : ℕ) (x : ℝ) : |x + ((m ^ 2 : ℕ) : ℝ)| ≤ |x| + |(m : ℝ) ^ 2| := by
  -- >>> GAP g2 (gate): one `rw` that restates the goal, then one `exact` with a Mathlib lemma.
  rw [Nat.cast_pow]
  exact abs_add_le x _
  -- <<< GAP g2

/-- Below a quotient by a positive number, or below after multiplying back: the same claim. -/
theorem lt_quotient_iff (a b c : ℝ) (hc : 0 < c) : a < b / c ↔ a * c < b := by
  -- >>> GAP g3 (gate): one `exact` with a Mathlib lemma.
  exact lt_div_iff₀ hc
  -- <<< GAP g3

/-- If `a - b` is negative, then `a` is below `b`. -/
theorem lt_of_negative_gap (a b : ℝ) (h : a - b < 0) : a < b := by
  -- >>> GAP g4 (gate): one `exact` with a Mathlib lemma.
  exact sub_neg.mp h
  -- <<< GAP g4

/-- Multiplying both sides of `b ≤ c` by a nonnegative number `a` keeps `≤`; the product on the
right is written with `a` first. -/
theorem scale_swapped_keeps_le (a b c : ℝ) (hbc : b ≤ c) (ha : 0 ≤ a) : b * a ≤ a * c := by
  -- >>> GAP g5 (gate): one `rw` that restates the goal, then one `exact` with a Mathlib lemma.
  rw [mul_comm a c]
  exact mul_le_mul_of_nonneg_right hbc ha
  -- <<< GAP g5

/-- A prime number `p` has `1` among the members of `Finset.range p`, the numbers below `p`. -/
theorem one_below_prime (p : ℕ) (hp : p.Prime) : 1 ∈ Finset.range p := by
  -- >>> GAP g6 (gate): one `rw` that restates the goal, then one `exact` with a Mathlib lemma.
  rw [Finset.mem_range]
  exact hp.one_lt
  -- <<< GAP g6

/-- Powers of a number above 1 grow strictly with the exponent. -/
theorem power_grows (a : ℝ) (m n : ℕ) (ha : 1 < a) (hmn : m < n) : a ^ m < a ^ n := by
  -- >>> GAP g7 (gate): one `exact` with a Mathlib lemma.
  exact pow_lt_pow_right₀ ha hmn
  -- <<< GAP g7

/-- The absolute value of a product is the product of the absolute values. -/
theorem abs_of_product (a b : ℝ) : |a * b| = |a| * |b| := by
  -- >>> GAP g8 (gate): one `rw` with a Mathlib lemma.
  rw [abs_mul]
  -- <<< GAP g8

end LemmaHuntTwin
