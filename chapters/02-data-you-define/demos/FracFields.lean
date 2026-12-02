-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FracFields
What is `half.den`: a value stored inside an object, or a function applied to `half`? After
`{ half with den := 3 }`, what does `half.den` say? And which pairs does cross-multiplication
relate, once the pair (0, 0) is a fraction too?
-/
namespace FracFields

/-- A fraction `num / den` with natural-number parts. Nothing stops `den` from being 0. -/
structure Frac where
  num : Nat
  den : Nat

/-- One half. -/
def half : Frac := ⟨1, 2⟩

/-- Five sevenths. -/
def fiveSevenths : Frac := ⟨5, 7⟩

/-- The pair (0, 0). -/
def zz : Frac := ⟨0, 0⟩

/-- Do `f` and `g` name the same number? Cross-multiply: a/b = c/d when a ⋅ d = c ⋅ b. -/
def Frac.sameValue (f g : Frac) : Bool := f.num * g.den == g.num * f.den

/-- info: Frac.den : Frac → Nat -/
#guard_msgs in
#check @Frac.den

/-- `half`, with one field replaced. -/
def third : Frac := { half with den := 3 }

#eval half.den -- @at halfDen
#eval third.den -- @at thirdDen
#eval half.2 -- @at halfSecond

/-- The same fields, written with field names in another place. -/
def sameFields : Frac := { num := 1, den := 2 }

example : half = sameFields := rfl

#eval half.sameValue zz && zz.sameValue fiveSevenths -- @at chain
#eval half.sameValue fiveSevenths -- @at ends

end FracFields
