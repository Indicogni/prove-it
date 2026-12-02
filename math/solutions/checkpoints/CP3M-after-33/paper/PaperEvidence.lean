-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.IntervalCases
/-!
# PaperEvidence
Maintainer evidence for `RUBRIC.md` and the paper task (not a learner file). Each claim about what
is true is a declaration here. Checked by `./prove check` with `PaperEvidence.check.toml`
(`expect = "pass"`).
-/
namespace PaperEvidence

/-! ## Part 1: the claim, by the route of the model proof -/

/-- The key identity, for `x ≠ 0`. -/
theorem key (x : ℝ) (hx : x ≠ 0) : x + 1 / x - 2 = (x - 1) ^ 2 / x := by
  field_simp
  ring

/-- The claim. -/
theorem add_inv_ge_two (x : ℝ) (hx : 0 < x) : x + 1 / x ≥ 2 := by
  have h := key x hx.ne'
  have : 0 ≤ (x - 1) ^ 2 / x := by positivity
  linarith

/-- The multiplying route: from `(x - 1) ^ 2 ≥ 0`, `x ^ 2 + 1 ≥ 2 * x`. -/
example (x : ℝ) : x ^ 2 + 1 ≥ 2 * x := by nlinarith [sq_nonneg (x - 1)]

/-- Multiplying both sides by a negative number reverses the inequality: at `x = -1`, `x ^ 2 + 1 ≥ 2 * x`
holds but `x + 1 / x ≥ 2` does not. -/
example : ((-1 : ℝ)) ^ 2 + 1 ≥ 2 * (-1) ∧ ¬ ((-1 : ℝ) + 1 / (-1) ≥ 2) := by norm_num

/-- Equality holds at `x = 1`. -/
example : (1 : ℝ) + 1 / 1 = 2 := by norm_num

/-- And only there, for `x > 0`. -/
example (x : ℝ) (hx : 0 < x) (h : x + 1 / x = 2) : x = 1 := by
  have hk := key x hx.ne'
  have h0 : (x - 1) ^ 2 / x = 0 := by linarith
  have h1 : (x - 1) ^ 2 = 0 := by
    rcases div_eq_zero_iff.mp h0 with h2 | h2
    · exact h2
    · linarith
  nlinarith [sq_nonneg (x - 1)]

/-! ## Part 2 -/

/-- 2.1: without `0 < x` the statement is false, at a negative number and at the junk point 0. -/
example : ¬ ∀ x : ℝ, x + 1 / x ≥ 2 := by
  intro h
  have := h (-1)
  norm_num at this
example : ¬ ((0 : ℝ) + 1 / 0 ≥ 2) := by norm_num
example : ¬ ((-1 : ℝ) + 1 / (-1) ≥ 2) := by norm_num

/-- 2.2: over ℕ, with `1 ≤ x`, the statement is true, but `1 / x` is 0 from `x = 2` on. -/
example : ∀ x : ℕ, 1 ≤ x → x + 1 / x ≥ 2 := by
  intro x hx
  rcases Nat.lt_or_ge x 2 with h | h
  · interval_cases x
    decide
  · rw [Nat.div_eq_of_lt (by omega)]
    omega
example : (1 : ℕ) / 2 = 0 ∧ (1 : ℕ) / 5 = 0 ∧ (1 : ℕ) + 1 / 1 = 2 := by decide
/-- 2.2: over ℕ with no hypothesis, it fails at 0, through the junk value `1 / 0 = 0`. -/
example : ¬ ((0 : ℕ) + 1 / 0 ≥ 2) := by decide

/-- 2.3: dividing by `x` needs `x ≠ 0` for the key identity; at 0 both sides are junk and differ. -/
example : (0 : ℝ) + 1 / 0 - 2 ≠ (0 - 1) ^ 2 / 0 := by norm_num

end PaperEvidence
