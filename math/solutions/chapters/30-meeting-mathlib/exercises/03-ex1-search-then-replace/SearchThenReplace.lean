-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SearchThenReplace
Warm-up for lesson 30-03. Three facts Mathlib already proves, about real numbers. For each one,
let `exact?` find the lemma, then put the line it prints in place of the search. What does each
lemma's statement say, read aloud?
-/
namespace SearchThenReplace

/-- A real number times itself is never negative. -/
theorem square_self_nonneg (a : ℝ) : 0 ≤ a * a := by
  -- >>> GAP g1 (warm-up): one line that names the lemma the search finds.
  exact mul_self_nonneg a
  -- <<< GAP g1

/-- The absolute value of a real number is never negative. -/
theorem abs_nonneg_here (x : ℝ) : 0 ≤ |x| := by
  -- >>> GAP g2 (warm-up): one line that names the lemma the search finds.
  exact abs_nonneg x
  -- <<< GAP g2

/-- The square of a sum, multiplied out. -/
theorem sum_square (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by
  -- >>> GAP g3 (warm-up): one line that names the lemma the search finds.
  exact add_pow_two a b
  -- <<< GAP g3

end SearchThenReplace
