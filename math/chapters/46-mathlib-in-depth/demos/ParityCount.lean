-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Algebra.Field.ZMod

/-!
# ParityCount
Lesson 46-01, code lens: the parity check on four-bit words, as a linear map over `ZMod 2`, with
the field instance imported this time. How many four-bit words are there, and how many of them
pass the check (have an even number of ones)? Lean counts both by listing every word.
-/
namespace ParityCount

open Module

/-- The parity check: the sum of the four bits of a word, in `ZMod 2`. -/
def parity : (Fin 4 → ZMod 2) →ₗ[ZMod 2] ZMod 2 where
  toFun v := v 0 + v 1 + v 2 + v 3
  map_add' v w := by
    simp only [Pi.add_apply]
    ring
  map_smul' c v := by
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
    ring

#eval (Finset.univ : Finset (Fin 4 → ZMod 2)).card -- @at words

#eval (Finset.univ.filter (fun v : Fin 4 → ZMod 2 => parity v = 0)).card -- @at passing

/-- info: 0 -/
#guard_msgs in
#eval parity ![1, 1, 0, 0]

/-- info: 1 -/
#guard_msgs in
#eval parity ![1, 1, 1, 0]

end ParityCount
