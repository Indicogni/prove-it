-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# LemmaHunt
Gate 30: eight goals about real and natural numbers, and Mathlib proves each of them already.
Five goals close with one line: `exact` and the lemma applied to the hypotheses, or, for the last
goal, either that or one `rw`. Three goals are written in a shape on which `exact?` finds nothing:
restate each with one `rw [...]`, then close it with one `exact`. Search tactics help while you work; the answer you leave in
the file names the lemma.
-/
namespace LemmaHunt

axiom inv_pos_fact (x : ℝ) (hx : 0 < x) : 0 < x⁻¹

/-- The inverse of a positive real number is positive. -/
theorem inverse_positive (x : ℝ) (hx : 0 < x) : 0 < x⁻¹ := by
  -- >>> GAP g1 (gate): one `exact` with a Mathlib lemma.
  exact inv_pos_fact x hx
  -- <<< GAP g1

/-- The distance from `x` to `y` is the distance from `y` to `x`. -/
theorem distance_symm (x y : ℝ) : |x - y| = |y - x| := by
  -- >>> GAP g2 (gate): one `exact` with a Mathlib lemma.
  exact abs_sub_comm x y
  -- <<< GAP g2

/-- Dividing both sides by a positive number keeps a strict inequality. -/
theorem divide_keeps_lt (a b c : ℝ) (hab : a < b) (hc : 0 < c) : a / c < b / c := by
  -- >>> GAP g3 (gate): one `exact` with a Mathlib lemma.
  exact div_lt_div_of_pos_right hab hc
  -- <<< GAP g3

/-- If `a - b` is positive, then `b` is below `a`. -/
theorem lt_of_positive_gap (a b : ℝ) (h : 0 < a - b) : b < a := by
  -- >>> GAP g4 (gate): one `exact` with a Mathlib lemma.
  exact sub_pos.mp h
  -- <<< GAP g4

/-- Multiplying both sides of `b ≤ c` by a nonnegative number `a` keeps `≤`; the product on the
right is written with `a` second. -/
theorem scale_keeps_le (a b c : ℝ) (hbc : b ≤ c) (ha : 0 ≤ a) : a * b ≤ c * a := by
  -- >>> GAP g5 (gate): one `rw` that restates the goal, then one `exact` with a Mathlib lemma.
  rw [mul_comm c a]
  exact mul_le_mul_of_nonneg_left hbc ha
  -- <<< GAP g5

/-- A prime number is not among `0` and `1`, the members of `Finset.range 2`. -/
theorem prime_not_below_two (p : ℕ) (hp : p.Prime) : p ∉ Finset.range 2 := by
  -- >>> GAP g6 (gate): one `rw` that restates the goal, then one `exact` with a Mathlib lemma.
  rw [Finset.mem_range, not_lt]
  exact hp.two_le
  -- <<< GAP g6

/-- For natural numbers `m` and `n`, the square of their sum, computed in `ℕ` and read as a real
number, is at most twice the sum of their squares. -/
theorem cast_sum_square_le (m n : ℕ) :
    (((m + n) ^ 2 : ℕ) : ℝ) ≤ 2 * ((m : ℝ) ^ 2 + (n : ℝ) ^ 2) := by
  -- >>> GAP g7 (gate): one `rw` that moves the cast, then one `exact` with a Mathlib lemma.
  rw [Nat.cast_pow, Nat.cast_add]
  exact add_sq_le
  -- <<< GAP g7

/-- A sum times a difference is the difference of the squares. -/
theorem difference_of_squares (a b : ℝ) : (a + b) * (a - b) = a ^ 2 - b ^ 2 := by
  -- >>> GAP g8 (gate): one `exact` or one `rw`, with a Mathlib lemma.
  rw [sq_sub_sq]
  -- <<< GAP g8

end LemmaHunt
