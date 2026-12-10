-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
/-!
# Leaves
Stage 2 of the blueprint of `AmGm.lean`: sentence 2, the leaf with the idea in it, is proved;
sentences 1 and 3 are still `sorry`, so the result is still blocked. The namespace is the file's
own, `AmGmLeaves`, so that an export can import this file beside `AmGm.lean`.

The paper proof, one claim per sentence:
1. For `0 ≤ a`, `√(a * b) = √a * √b` (`sqrt_mul_eq`).
2. For all reals `x` and `y`, `2 * x * y ≤ x ^ 2 + y ^ 2`, because `(x - y) ^ 2 ≥ 0` (`two_mul_le`).
3. For `0 ≤ a`, `√a ^ 2 = a` (`sq_sqrt_eq`).
4. So `√(a * b) = √a * √b ≤ (√a ^ 2 + √b ^ 2) / 2 = (a + b) / 2` (`am_gm_two`).
-/
namespace AmGmLeaves

theorem sqrt_mul_eq (a b : ℝ) (ha : 0 ≤ a) : √(a * b) = √a * √b := sorry

theorem two_mul_le (x y : ℝ) : 2 * x * y ≤ x ^ 2 + y ^ 2 := by
  nlinarith [sq_nonneg (x - y)]

theorem sq_sqrt_eq (a : ℝ) (ha : 0 ≤ a) : √a ^ 2 = a := sorry

theorem am_gm_two (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) : √(a * b) ≤ (a + b) / 2 := by
  have h := two_mul_le √a √b
  rw [sq_sqrt_eq a ha, sq_sqrt_eq b hb] at h
  rw [sqrt_mul_eq a b ha]
  linarith

end AmGmLeaves
