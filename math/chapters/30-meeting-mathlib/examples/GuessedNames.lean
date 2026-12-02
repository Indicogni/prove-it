-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# GuessedNames
Lesson 30-02: names guessed from Mathlib's naming convention, then checked. Two goals for the
Tactic Predictor (anchors `g1` and `g2`), and short uses of the lemmas the lesson decodes, one of
them applied twice in one line. Each
anchored goal is an `example`, so a search tactic run there finds only the library.
-/
namespace GuessedNames

/-- The two-squares inequality. Does a name spelled from the convention close it as written?
This proof follows the paper proof instead: a square is at least zero, then multiply it out. -/
example (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  have h := sq_nonneg (a - b) -- @at g1
  rw [sub_sq', sub_nonneg] at h -- @at g1r
  exact h -- @at g1e

/-- `z` is added on the left of both sides of `x ≤ y`. Which lemma adds it there? -/
example (x y z : ℝ) (h : x ≤ y) : z + x ≤ z + y := by
  exact add_le_add_right h z -- @at g2

/-- The length of an append, for lists of natural numbers. -/
theorem length_of_append (xs ys : List ℕ) : (xs ++ ys).length = xs.length + ys.length := by
  exact List.length_append -- @at l1

/-- The square of a positive number, as a product, is positive. -/
theorem square_pos (x : ℝ) (hx : 0 < x) : 0 < x * x := by
  exact mul_pos hx hx -- @at p1

/-- A product of three positive numbers is positive: one lemma, applied twice. -/
theorem triple_pos (a b c : ℝ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) : 0 < a * b * c := by
  exact mul_pos (mul_pos ha hb) hc -- @at t1

/-- The same proof in two steps: first name what the inner application proves. -/
theorem triple_pos_steps (a b c : ℝ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
    0 < a * b * c := by
  have hab := mul_pos ha hb -- @at t2
  exact mul_pos hab hc -- @at t3

/-- From `3 ≤ x`, the difference `x - 3` is at least zero. -/
theorem minus_three_nonneg (x : ℝ) (h : 3 ≤ x) : 0 ≤ x - 3 := by
  exact sub_nonneg.mpr h -- @at i1

/-- If the larger of `x` and `0` is at most `5`, then `x` is at most `5`. -/
theorem le_five_of_max (x : ℝ) (h : max x 0 ≤ 5) : x ≤ 5 := by
  exact (max_le_iff.mp h).1 -- @at i2

/-- A square of a real number is at least zero. -/
theorem square_nonneg (x : ℝ) : 0 ≤ x ^ 2 := by
  exact sq_nonneg x -- @at q1

end GuessedNames
