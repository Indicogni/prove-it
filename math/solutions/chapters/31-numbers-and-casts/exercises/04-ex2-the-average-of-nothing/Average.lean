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
# Average
Core for lesson 31-04: the average latency of `count` requests whose times add up to `total`.
Prove the law that needs a guard, the value with no requests, that the law fails without its
guard, and an exact half. Rational numbers only; nothing here models a clock or a real service.
-/
namespace Average

/-- The average of `count` measurements whose sum is `total`. -/
def average (total count : ℕ) : ℚ := (total : ℚ) / count

/-- With at least one request, the average times the count gives back the total. -/
theorem average_mul (total count : ℕ) (h : count ≠ 0) : average total count * count = total := by
  -- >>> GAP g1 (core): prove the law for a count that is not zero.
  unfold average
  field_simp
  -- <<< GAP g1

/-- With no requests, the average is the junk value `0`. -/
theorem average_zero (total : ℕ) : average total 0 = 0 := by
  -- >>> GAP g2 (core): show the average of no requests is 0.
  simp [average]
  -- <<< GAP g2

/-- Without its guard, the law `average_mul` is false. -/
theorem average_mul_needs_guard : ¬ ∀ total count : ℕ, average total count * count = total := by
  -- >>> GAP g3 (core): show the law fails without its guard.
  intro h
  have h1 := h 1 0
  simp [average] at h1
  -- <<< GAP g3

/-- Half of an even natural number, computed in `ℕ`, is the exact half in `ℚ`. -/
theorem half_even (n : ℕ) (h : 2 ∣ n) : ((n / 2 : ℕ) : ℚ) = n / 2 := by
  -- Use `qify` with the evenness fact `h`, as 31-04's `mid_eq_mean` does; the check requires it.
  -- >>> GAP g4 (core): show the half is exact when n is even.
  qify [h]
  -- <<< GAP g4

/-- Witness: `average_mul` where its guard holds, at `count := 4`. -/
theorem average_mul_witness : average 10 4 * (4 : ℕ) = (10 : ℕ) :=
  average_mul 10 4 (by decide)

/-- Witness: `half_even` where its guard holds, at `n := 6`. -/
theorem half_even_witness : ((6 / 2 : ℕ) : ℚ) = (6 : ℕ) / 2 :=
  half_even 6 (by decide)

end Average
