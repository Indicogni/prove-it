-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ResidueMap
Lesson 40-00. The remainder of `n` on division by a positive divisor `d`, returned as a value of
`Fin d.val`: a number together with a proof that it is below `d`. The divisor is itself a pair, a
number and a proof that it is positive. Where does the bound of the remainder come from, and what
do you see when the divisor is taken apart into its two pieces?
-/
namespace ResidueMap

/-- The residue of `n` modulo a positive divisor `d`: the remainder, packed with its bound. -/
def residue (d : {d : Nat // 0 < d}) (n : Nat) : Fin d.1 :=
  ⟨n % d.1, Nat.mod_lt n d.2⟩

/-- The divisor 5, built as a pair: the number 5 and a proof that it is positive. -/
def five : {d : Nat // 0 < d} := ⟨5, by decide⟩

#eval residue five 17 -- @at r17

#eval residue five 40 -- @at r40

/-- The number inside a residue is below the divisor. The proof takes the divisor apart. Which
hypotheses appear, and which of them gives the bound? -/
theorem residue_val_lt (d : {d : Nat // 0 < d}) (n : Nat) : (residue d n).val < d.1 := by
  obtain ⟨v, hv⟩ := d -- @at p1
  show n % v < v -- @at p2
  exact Nat.mod_lt n hv -- @at p3

end ResidueMap
