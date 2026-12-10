-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Data.ZMod.Basic

/-!
# Codeword
Warm-up for lesson 46-01. The parity check sends a four-bit word to the sum of its bits in
`ZMod 2`. A word passes the check when it lies in the kernel. Does the word `1010` pass? Lean does
not see through `∈ LinearMap.ker` by itself: which layer of the area says what membership means?
-/
namespace Codeword

/-- The parity check: the sum of the four bits of a word, in `ZMod 2`. -/
def parity : (Fin 4 → ZMod 2) →ₗ[ZMod 2] ZMod 2 where
  toFun v := v 0 + v 1 + v 2 + v 3
  map_add' v w := by
    simp only [Pi.add_apply]
    ring
  map_smul' c v := by
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
    ring

/-- The word `1010` has an even number of ones, so it is in the kernel of the parity check. -/
theorem codeword_in_kernel : ![(1 : ZMod 2), 0, 1, 0] ∈ LinearMap.ker parity := by
  -- >>> GAP g1 (warm-up): turn membership into an equation, then let Lean compute it.
  rw [LinearMap.mem_ker]
  decide
  -- <<< GAP g1

end Codeword
