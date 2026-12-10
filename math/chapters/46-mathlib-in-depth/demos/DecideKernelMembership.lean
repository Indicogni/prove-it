-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Algebra.Field.ZMod

/-!
# DecideKernelMembership
Lesson 46-01, exercise 46-01-ex1: does the word `1010` pass the parity check? `ZMod 2` has two
elements and the word has four bits, so can `decide` settle membership in the kernel by itself?
And what does `simp` leave if you unfold the check without telling it how `ZMod 2` adds?
-/
namespace DecideKernelMembership

/-- The parity check: the sum of the four bits of a word, in `ZMod 2`. -/
def parity : (Fin 4 → ZMod 2) →ₗ[ZMod 2] ZMod 2 where
  toFun v := v 0 + v 1 + v 2 + v 3
  map_add' v w := by
    simp only [Pi.add_apply]
    ring
  map_smul' c v := by
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
    ring

/--
error: unsolved goals
⊢ 1 + 1 = 0
-/
#guard_msgs (whitespace := lax) in
example : ![(1 : ZMod 2), 0, 1, 0] ∈ LinearMap.ker parity := by
  rw [LinearMap.mem_ker]
  simp [parity]

example : ![(1 : ZMod 2), 0, 1, 0] ∈ LinearMap.ker parity := by
  decide

end DecideKernelMembership
