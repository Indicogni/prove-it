-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.SpecificGroups.Dihedral
import Mathlib.FieldTheory.Finite.Basic

/-!
# LagrangeTool
Lesson 36-04: Lagrange's theorem used as a tool. Mathlib proves once, for every finite group, that
an element raised to the size of the group gives `1`. What does that say about the moves of the
square, and about the units modulo a prime? Which library fact supplies the size in each case?
-/
namespace LagrangeTool

open DihedralGroup

/-- Every move of the square, repeated eight times. Which size does `pow_card_eq_one` want, and
where does the number of moves come from? -/
theorem square_pow_eight (g : DihedralGroup 4) : g ^ 8 = 1 := by
  have h8 : Fintype.card (DihedralGroup 4) = 8 := DihedralGroup.card -- @at q1
  rw [← h8] -- @at q2
  exact pow_card_eq_one -- @at q3

/-- Fermat's little theorem, for the units modulo a prime `p`: the residues that have an inverse.
What does the exponent `p - 1` have to do with the group? -/
theorem fermat_units (p : ℕ) [Fact p.Prime] (a : (ZMod p)ˣ) : a ^ (p - 1) = 1 := by
  rw [← ZMod.card_units p] -- @at f1
  exact pow_card_eq_one -- @at f2

/-! The exponent example: a large power modulo 7, and the same power with the exponent reduced
modulo 6, the number of units modulo 7. -/

#eval (3 : ZMod 7) ^ 100 -- @at pow100

#eval (3 : ZMod 7) ^ 4 -- @at pow4

#eval Fintype.card (ZMod 7)ˣ -- @at units7

/-- Lean checks the reduced exponent by computing both sides. -/
theorem three_pow_hundred : (3 : ZMod 7) ^ 100 = 3 ^ 4 := by
  decide

/-- A power modulo 7 with the exponent first reduced modulo 6, as fast modular-exponentiation code
does. For which residues `a` does it agree with `a ^ n`? -/
def powReduced (a : ZMod 7) (n : ℕ) : ZMod 7 := a ^ (n % 6)

#eval powReduced 3 100 -- @at red3

#eval powReduced 0 6 -- @at red0

#eval (0 : ZMod 7) ^ 6 -- @at zero6

/-! The powers of 3, 2 and 6 modulo 7, from the first power to the sixth. -/

#eval (List.range 6).map (fun k => (3 : ZMod 7) ^ (k + 1)) -- @at powers3

#eval (List.range 6).map (fun k => (2 : ZMod 7) ^ (k + 1)) -- @at powers2

#eval (List.range 6).map (fun k => (6 : ZMod 7) ^ (k + 1)) -- @at powers6

end LagrangeTool
