-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# GaussPairing
The schoolroom story of the sum `0 + 1 + … + (n - 1)`: write it forwards and backwards, add the
two rows term by term, and every column holds the same total. Can Lean follow that argument
without induction? The subtraction `n - 1` is on `ℕ`, so the statement at `n = 0` deserves a look.
-/
namespace GaussPairing

/-- Twice the sum of the numbers below `n` is `n * (n - 1)`, by pairing each term with its mirror. -/
theorem two_mul_sum_range_pairing (n : ℕ) : 2 * ∑ i ∈ Finset.range n, i = n * (n - 1) := by
  have h := Finset.sum_range_reflect (fun i => i) n
  rw [two_mul]
  nth_rw 2 [← h]
  rw [← Finset.sum_add_distrib]
  rw [Finset.sum_congr rfl (g := fun _ => n - 1)]
  · rw [Finset.sum_const, Finset.card_range, smul_eq_mul]
  · intro i hi
    rw [Finset.mem_range] at hi
    omega

end GaussPairing
