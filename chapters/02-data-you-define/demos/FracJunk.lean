-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FracJunk
A fraction stored as two natural numbers. `half` and `alsoHalf` name the same number: are they the
same value of `Frac`? And what does the cross-multiplication test say about the pair (0, 0)?
-/
namespace FracJunk

/-- A fraction `num / den` with natural-number parts. Nothing stops `den` from being 0. -/
structure Frac where
  num : Nat
  den : Nat

/-- One half. -/
def half : Frac := ⟨1, 2⟩

/-- Two quarters. -/
def alsoHalf : Frac := ⟨2, 4⟩

/-- Do `f` and `g` name the same number? Cross-multiply: a/b = c/d when a ⋅ d = c ⋅ b. -/
def Frac.sameValue (f g : Frac) : Bool := f.num * g.den == g.num * f.den

/-- info: true -/
#guard_msgs in
#eval half.sameValue alsoHalf

/-- info: false -/
#guard_msgs in
#eval half.den == alsoHalf.den

/-- info: true -/
#guard_msgs in
#eval (⟨0, 0⟩ : Frac).sameValue half

/-- info: true -/
#guard_msgs in
#eval (⟨0, 0⟩ : Frac).sameValue ⟨5, 7⟩

#eval half.sameValue alsoHalf -- @at halves
#eval (⟨0, 0⟩ : Frac).sameValue ⟨5, 7⟩ -- @at zeroZero

end FracJunk
