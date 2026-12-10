-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# TuplesAsFunctions
The live-link item of lesson 40-05's `:::from-math` fold (AUTHORING §2.7): the third design for a
sequence of exactly `n` values, a function out of `Fin n`, as Mathlib uses it for tuples and
matrices. Coefficients of a polynomial are a function `Fin n → ℝ`; multiplying by `c` is
`fun i => c * a i`, with no recursion and no length theorem. `import Mathlib` keeps the playground
link working whichever Mathlib release the playground runs. The file is ungraded.
-/
namespace TuplesAsFunctions

/-- The coefficients of `3 + 5·x + 7·x²`, as a function out of `Fin 3`. -/
def coeffs : Fin 3 → ℝ := ![3, 5, 7]

/-- Its value at `x = 1` is the sum of the coefficients. -/
theorem value_at_one : ∑ i, coeffs i = 15 := by
  simp [coeffs, Fin.sum_univ_three]
  norm_num

/-- A matrix in Mathlib is a function of two indices. -/
example : Matrix (Fin 2) (Fin 2) ℝ = (Fin 2 → Fin 2 → ℝ) := rfl

/-- Multiplying every coefficient by `c` multiplies the value at 1 by `c`, for any length `n`. -/
theorem sum_scale {n : ℕ} (c : ℝ) (a : Fin n → ℝ) : ∑ i, c * a i = c * ∑ i, a i := by
  rw [Finset.mul_sum]

/-- Joining tuples: the length is `m + n` again, so the empty tuple on the left comes back only
after its index is renamed by `Fin.cast`. -/
example {n : ℕ} (v : Fin n → ℝ) : Fin.append (Fin.elim0 : Fin 0 → ℝ) v = v ∘ Fin.cast (by omega) :=
  Fin.elim0_append v

end TuplesAsFunctions
