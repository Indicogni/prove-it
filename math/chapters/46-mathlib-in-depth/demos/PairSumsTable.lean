-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.FinCases

/-!
# PairSumsTable
Lesson 46-01, before the second prediction: the pair-sums map `(x, y, z) ↦ (x + y, y + z)` from
`ℚ³` to `ℚ²` on four inputs. Which of them does it send to `(0, 0)`?
-/
namespace PairSumsTable

/-- The pair sums of a vector in `ℚ³`, as in `examples/PairSums.lean`. -/
def pairSums : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ) where
  toFun v := ![v 0 + v 1, v 1 + v 2]
  map_add' v w := by
    ext i
    fin_cases i <;> simp <;> ring
  map_smul' c v := by
    ext i
    fin_cases i <;> simp <;> ring

#eval pairSums ![1, -1, 1] -- @at t1

#eval pairSums ((2 : ℚ) • ![1, -1, 1]) -- @at t2

#eval pairSums ![1, 0, 0] -- @at t3

#eval pairSums ![1, 2, 3] -- @at t4

end PairSumsTable
