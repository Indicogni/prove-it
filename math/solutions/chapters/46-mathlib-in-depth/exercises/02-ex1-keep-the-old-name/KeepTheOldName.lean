-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Algebra.Field.ZMod
import Mathlib.Tactic.Linter.Lint
/-!
# KeepTheOldName
Warm-up item (code lens) for lesson 46-02. A pull request renames the parity check of four-bit
words from `parity` to `parityCheck`, a name that says what the map is for. Files written before
the rename still say `parity`. Keep that name working for them, to Mathlib's standard: what must
the old name carry so that their authors learn the new one?
-/
namespace KeepTheOldName

open Module

/-- The parity check of a four-bit word: the sum of its bits in `ZMod 2`. A word passes the check
when the sum is `0`, that is, when it has an even number of ones. -/
def parityCheck : (Fin 4 → ZMod 2) →ₗ[ZMod 2] ZMod 2 where
  toFun v := v 0 + v 1 + v 2 + v 3
  map_add' v w := by
    simp only [Pi.add_apply]
    ring
  map_smul' c v := by
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
    ring

-- >>> GAP s1 (warm-up): the old public name `parity`. -- @shipped
/-- The parity check under its old name, kept for files written before the rename. Use
`parityCheck`. -/
@[deprecated parityCheck (since := "2026-12-08")]
def parity : (Fin 4 → ZMod 2) →ₗ[ZMod 2] ZMod 2 :=
  parityCheck
-- <<< GAP s1

theorem parityCheck_apply (v : Fin 4 → ZMod 2) : parityCheck v = v 0 + v 1 + v 2 + v 3 := rfl

theorem parityCheck_surjective : Function.Surjective parityCheck := by
  intro b
  refine ⟨![b, 0, 0, 0], ?_⟩
  simp [parityCheck_apply]

theorem finrank_ker_parityCheck : finrank (ZMod 2) (LinearMap.ker parityCheck) = 3 := by
  have h := LinearMap.finrank_range_add_finrank_ker parityCheck
  rw [LinearMap.range_eq_top.mpr parityCheck_surjective, finrank_top, Module.finrank_self,
    Module.finrank_fin_fun] at h
  omega

end KeepTheOldName
