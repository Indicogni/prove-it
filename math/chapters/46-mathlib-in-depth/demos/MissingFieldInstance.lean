-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Data.ZMod.Basic

/-!
# MissingFieldInstance
Lesson 46-01: the parity check on four-bit words, a linear map over `ZMod 2`, and rank–nullity
applied to it. The file imports linear algebra and `ZMod`, and nothing else. Two is prime, so
`ZMod 2` is a field. Does Lean know that here?
-/
namespace MissingFieldInstance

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

theorem dimensions_add_up :
    finrank (ZMod 2) (LinearMap.range parity) + finrank (ZMod 2) (LinearMap.ker parity) =
      finrank (ZMod 2) (Fin 4 → ZMod 2) :=
  LinearMap.finrank_range_add_finrank_ker parity

/-!
The only instance offered for `HasRankNullity` here is stated for division rings. Does Lean find
`DivisionRing (ZMod 2)` in this file? The trace shows each step of its search.
-/

/--
error: failed to synthesize
  DivisionRing (ZMod 2)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
---
trace: [Meta.synthInstance] ❌️ DivisionRing (ZMod 2)
  [Meta.synthInstance] ✅️ new goal DivisionRing (ZMod 2)
    [Meta.synthInstance.instances] #[@Field.toDivisionRing]
  [Meta.synthInstance.apply] ✅️ apply @Field.toDivisionRing to DivisionRing (ZMod 2)
    [Meta.synthInstance.tryResolve] ✅️ DivisionRing (ZMod 2) ≟ DivisionRing (ZMod 2)
    [Meta.synthInstance] ✅️ no instances for Field (ZMod 2)
      [Meta.synthInstance.instances] #[]
  [Meta.synthInstance] result <not-available>
---
trace: [Meta.synthInstance] ✅️ OfNat ℕ 2
  [Meta.synthInstance] ✅️ new goal OfNat ℕ 2
    [Meta.synthInstance.instances] #[@Lean.Grind.Semiring.ofNat, @instOfNatAtLeastTwo, instOfNatNat]
  [Meta.synthInstance.apply] ✅️ apply instOfNatNat to OfNat ℕ 2
    [Meta.synthInstance.tryResolve] ✅️ OfNat ℕ 2 ≟ OfNat ℕ 2
    [Meta.synthInstance.answer] ✅️ OfNat ℕ 2
  [Meta.synthInstance] result instOfNatNat 2
-/
#guard_msgs in
set_option trace.Meta.synthInstance true in
#synth DivisionRing (ZMod 2)

/-- [Meta.synthInstance.instances] #[@DivisionRing.hasRankNullity] -/
#guard_msgs (substring := true) in
set_option trace.Meta.synthInstance true in
#synth HasRankNullity.{0, 0} (ZMod 2)

end MissingFieldInstance
