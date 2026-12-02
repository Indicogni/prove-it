-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FracDerived
A fraction stored as two natural numbers, with a derived printer and a derived `==`. How does
`#eval` print two quarters, and what does the derived `==` say about one half and two quarters?
-/
namespace FracDerived

/-- A fraction `num / den` with natural-number parts, with derived instances. -/
structure Frac where
  num : Nat
  den : Nat
  deriving Repr, BEq

/-- One half. -/
def half : Frac := ⟨1, 2⟩

/-- Two quarters. -/
def alsoHalf : Frac := ⟨2, 4⟩

/-- Do `f` and `g` name the same number? Cross-multiply: a/b = c/d when a ⋅ d = c ⋅ b. -/
def Frac.sameValue (f g : Frac) : Bool := f.num * g.den == g.num * f.den

/-- info: { num := 2, den := 4 } -/
#guard_msgs in
#eval alsoHalf

/-- info: [{ num := 1, den := 2 }, { num := 2, den := 4 }] -/
#guard_msgs in
#eval [half, alsoHalf]

/-- info: false -/
#guard_msgs in
#eval half == alsoHalf

/-- info: true -/
#guard_msgs in
#eval half.sameValue alsoHalf

end FracDerived
