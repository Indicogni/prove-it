-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
/-!
# AmGm
A worked example of the your-theorem capstone, mathematics thread: the inequality of arithmetic
and geometric means for two non-negative reals. This is the finished file, stage 3 of its
blueprint; `stages/FirstPlan.lean` is stage 1 as first written (milestone 7), `stages/Plan.lean`
stage 1 as restated, and `stages/Leaves.lean` stage 2.
`capstones/your-theorem/worked/math.md` tells the story milestone by milestone.

The paper proof, one claim per sentence:
1. For `0 ≤ a`, `√(a * b) = √a * √b` (`sqrt_mul_eq`).
2. For all reals `x` and `y`, `2 * x * y ≤ x ^ 2 + y ^ 2`, because `(x - y) ^ 2 ≥ 0` (`two_mul_le`).
3. For `0 ≤ a`, `√a ^ 2 = a` (`sq_sqrt_eq`).
4. So `√(a * b) = √a * √b ≤ (√a ^ 2 + √b ^ 2) / 2 = (a + b) / 2` (`am_gm_two`).
-/
namespace AmGm

/-- Sentence 1. -/
theorem sqrt_mul_eq (a b : ℝ) (ha : 0 ≤ a) : √(a * b) = √a * √b := Real.sqrt_mul ha b

/-- Sentence 2: no square root, no hypothesis. -/
theorem two_mul_le (x y : ℝ) : 2 * x * y ≤ x ^ 2 + y ^ 2 := by
  nlinarith [sq_nonneg (x - y)]

/-- Sentence 3. -/
theorem sq_sqrt_eq (a : ℝ) (ha : 0 ≤ a) : √a ^ 2 = a := Real.sq_sqrt ha

/-- The result: the geometric mean of two non-negative reals is at most their arithmetic mean. -/
theorem am_gm_two (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) : √(a * b) ≤ (a + b) / 2 := by
  have h := two_mul_le √a √b
  rw [sq_sqrt_eq a ha, sq_sqrt_eq b hb] at h
  rw [sqrt_mul_eq a b ha]
  linarith

/-! ## Witnesses -/

/-- The hypotheses can hold: `√4 = 2 ≤ 5 / 2`. -/
theorem am_gm_witness : √(1 * 4) ≤ (1 + 4) / 2 := am_gm_two 1 4 (by norm_num) (by norm_num)

/-- The bound is reached: for every `a ≥ 0` some `b ≥ 0` makes the two means equal. -/
theorem am_gm_attained (a : ℝ) (ha : 0 ≤ a) : ∃ b, 0 ≤ b ∧ √(a * b) = (a + b) / 2 :=
  ⟨a, ha, by rw [Real.sqrt_mul_self ha]; ring⟩

/-- The hypothesis of `am_gm_attained` can hold: at `a = 1`. -/
theorem am_gm_attained_witness : ∃ b, 0 ≤ b ∧ √(1 * b) = (1 + b) / 2 :=
  am_gm_attained 1 (by norm_num)

/-! ## Wrong versions the statements reject -/

/-- Without the hypotheses the claim is false: at `a = b = -1` the left side is `√1 = 1`. -/
theorem am_gm_needs_nonneg : ¬ ∀ a b : ℝ, √(a * b) ≤ (a + b) / 2 := by
  intro h
  have h1 := h (-1) (-1)
  norm_num at h1

/-- The quantifiers swapped are false: no single `b` makes the means equal for every `a`. -/
theorem am_gm_attained_swapped_false :
    ¬ ∃ b : ℝ, 0 ≤ b ∧ ∀ a : ℝ, 0 ≤ a → √(a * b) = (a + b) / 2 := by
  rintro ⟨b, _, h⟩
  have h0 := h 0 le_rfl
  have hb : b = 0 := by simp at h0; linarith
  subst hb
  have h1 := h 1 zero_le_one
  norm_num at h1

/-- A cast in the wrong place: dividing in `ℕ` before the cast rounds `3 / 2` down to `1`,
and `√2` is more than `1`. -/
theorem cast_after_division_false :
    ¬ ∀ a b : ℕ, √((a : ℝ) * b) ≤ (((a + b) / 2 : ℕ) : ℝ) := by
  intro h
  have h1 := h 1 2
  norm_num at h1

/-! ## Is the claim big enough? -/

/-- The result in one line: `nlinarith`, handed the three facts of a different argument (square
both sides). The facts are the proof; `am_gm_two` keeps the paper's. -/
example (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) : √(a * b) ≤ (a + b) / 2 := by
  nlinarith [Real.sq_sqrt (mul_nonneg ha hb), Real.sqrt_nonneg (a * b), sq_nonneg (a - b)]

/-- The cast in the right place: cast first, then divide in `ℝ`. -/
theorem am_gm_nat (a b : ℕ) : √((a : ℝ) * b) ≤ ((a : ℝ) + b) / 2 :=
  am_gm_two a b (Nat.cast_nonneg a) (Nat.cast_nonneg b)

end AmGm
