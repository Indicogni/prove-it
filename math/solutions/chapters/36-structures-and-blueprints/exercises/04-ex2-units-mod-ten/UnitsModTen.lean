-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.FieldTheory.Finite.Basic

/-!
# UnitsModTen
Core item for lesson 36-04. The units modulo 10 are the residues with an inverse modulo 10. Does
every one of them, raised to the fourth power, give `1`? Which group is Lagrange's theorem about
here, and how many elements does it have?
-/
namespace UnitsModTen

-- >>> GAP helpers (core): state and prove `totient_ten` here, as the README describes.
/-- Euler's totient of 10: four numbers below 10 share no factor with 10. -/
theorem totient_ten : Nat.totient 10 = 4 := by
  rfl
-- <<< GAP helpers

/-- Every unit modulo 10, raised to the fourth power, is `1`. -/
theorem units_mod_ten (a : (ZMod 10)ˣ) : a ^ 4 = 1 := by
  -- >>> GAP g1 (core): turn the exponent into the size of the group, then use the library.
  rw [← totient_ten]
  rw [← ZMod.card_units_eq_totient]
  exact pow_card_eq_one
  -- <<< GAP g1

end UnitsModTen
