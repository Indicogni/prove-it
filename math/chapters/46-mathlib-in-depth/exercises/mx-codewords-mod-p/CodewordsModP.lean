-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Algebra.Field.ZMod
import Mathlib.FieldTheory.Finiteness

/-!
# CodewordsModP
Words of three letters, each letter a residue modulo a prime `p`. A word is accepted when its
letters add up to `0` modulo `p`. How many words are accepted, for every prime at once?
-/
namespace CodewordsModP

open Module

variable (p : ℕ) [Fact p.Prime]

/-- The sum of the three letters of a word, modulo `p`. -/
def sum3 : (Fin 3 → ZMod p) →ₗ[ZMod p] ZMod p where
  toFun v := v 0 + v 1 + v 2
  map_add' v w := by
    simp only [Pi.add_apply]
    ring
  map_smul' c v := by
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
    ring

-- >>> GAP helpers (mixed): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- The accepted words fill two independent directions. -/
theorem finrank_ker_sum3 : finrank (ZMod p) (LinearMap.ker (sum3 p)) = 2 := by
  -- >>> GAP g1 (mixed): count dimensions.
  sorry -- GAP
  -- <<< GAP g1

/-- There are `p ^ 2` accepted words. -/
theorem card_ker_sum3 : Nat.card (LinearMap.ker (sum3 p)) = p ^ 2 := by
  -- >>> GAP g2 (mixed): turn a dimension into a count.
  sorry -- GAP
  -- <<< GAP g2

end CodewordsModP
