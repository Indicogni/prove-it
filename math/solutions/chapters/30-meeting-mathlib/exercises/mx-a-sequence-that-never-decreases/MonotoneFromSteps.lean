-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# MonotoneFromSteps
Mixed item 30-mx. A sequence of real numbers that never goes down from one step to the next never
drops below where it started. The file leaves out every other kind of sequence: only steps from
`n` to `n + 1` are compared.
-/
namespace MonotoneFromSteps

/-- If no step goes down, then no term is below the first. -/
theorem never_decreases (f : ℕ → ℝ) (h : ∀ n, f n ≤ f (n + 1)) : ∀ n, f 0 ≤ f n := by
  -- >>> GAP g1 (mixed): every term is at least the first.
  intro n
  induction n with
  | zero => exact le_refl (f 0)
  | succ k ih => exact le_trans ih (h k)
  -- <<< GAP g1

/-- Witness: `never_decreases` at the sequence `0, 1, 2, …` of natural numbers read as reals,
which grows by 1 at each step, so the hypothesis holds. -/
theorem never_decreases_witness : ∀ n : ℕ, ((0 : ℕ) : ℝ) ≤ (n : ℝ) :=
  never_decreases (fun n => (n : ℝ)) (fun n => Nat.cast_le.mpr (Nat.le_succ n))

end MonotoneFromSteps
