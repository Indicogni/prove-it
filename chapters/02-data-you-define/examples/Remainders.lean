-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Remainders
Arithmetic modulo 5 as a type of your own. Three instances say what a numeral means at this type,
how to add and how to multiply. What does the numeral `7` mean here? What is `3 * 4`? And what
happens to a value built without the numeral instance?
-/
namespace Remainders

/-- A remainder after division by 5, stored as a natural number. The type itself does not stop
anyone from writing `⟨7⟩`; only the instances below keep their results below 5. -/
structure Mod5 where
  val : Nat
  deriving Repr, BEq

/-- How to read a numeral `n` at type `Mod5`: keep its remainder after division by 5. -/
instance (n : Nat) : OfNat Mod5 n where
  ofNat := ⟨n % 5⟩

/-- Addition of remainders: add, then keep the remainder. -/
instance : Add Mod5 where
  add a b := ⟨(a.val + b.val) % 5⟩

/-- Multiplication of remainders: multiply, then keep the remainder. -/
instance : Mul Mod5 where
  mul a b := ⟨(a.val * b.val) % 5⟩

#eval (7 : Mod5) -- @at seven
#eval (5 : Mod5) -- @at five
#eval (7 : Mod5) == 2 -- @at sevenIsTwo
#eval (4 : Mod5) + 4 -- @at fourPlusFour
#eval (3 : Mod5) * 4 -- @at threeTimesFour
#eval (2 : Mod5) * 3 -- @at twoTimesThree
#eval [(1 : Mod5) * 2, 2 * 2, 3 * 2, 4 * 2] -- @at timesTwo

-- The same numeral at type `Nat`, for comparison.
#eval (7 : Nat) -- @at sevenNat
#eval 3 * 4 -- @at threeTimesFourNat

-- A value built with the anonymous constructor skips the numeral instance.
#eval (⟨7⟩ : Mod5) -- @at rawSeven
#eval (⟨7⟩ : Mod5) == 2 -- @at rawSevenIsTwo

-- Which instance did Lean find for the numeral `7` at type `Mod5`?
/-- info: instOfNatMod5 7 -/
#guard_msgs in
#synth OfNat Mod5 7

end Remainders
