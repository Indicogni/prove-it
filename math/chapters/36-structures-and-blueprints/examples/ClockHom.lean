-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Abel

/-!
# ClockHom
Lesson 36-03: two additive homomorphisms. Reading an integer on a 12-hour clock sends it to
`ZMod 12`, and Mathlib packages that map as `Int.castAddHom (ZMod 12)`. Which integers does it
send to `0`? Then doubling, `x ↦ x + x`, in any additive group where `x + y = y + x`: does it
respect addition, and which tactic does that bookkeeping?
-/
namespace ClockHom

/-- Which integers land on `0` on a 12-hour clock? -/
theorem clock_ker (n : ℤ) : Int.castAddHom (ZMod 12) n = 0 ↔ (12 : ℤ) ∣ n := by
  rw [Int.coe_castAddHom] -- @at c1
  exact ZMod.intCast_zmod_eq_zero_iff_dvd n 12 -- @at c2

/-- Doubling in an additive commutative group: `x` goes to `x + x`. -/
def double (A : Type) [AddCommGroup A] : A →+ A where
  toFun x := x + x
  map_zero' := by simp
  map_add' x y := by
    abel -- @at d1

end ClockHom
