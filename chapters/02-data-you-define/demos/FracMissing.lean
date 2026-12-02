-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FracMissing
`Frac` declares no instances. Lean prints one fraction; can it print a list of fractions? Can it
compare two fractions with `==`?
-/
namespace FracMissing

/-- A fraction `num / den` with natural-number parts, with no `deriving` clause. -/
structure Frac where
  num : Nat
  den : Nat

/-- One half. -/
def half : Frac := ⟨1, 2⟩

/-- Two quarters. -/
def alsoHalf : Frac := ⟨2, 4⟩

/-- info: { num := 1, den := 2 } -/
#guard_msgs in
#eval half

/--
error: could not synthesize a `Repr` or `ToString` instance for type
  List Frac
-/
#guard_msgs in
#eval [half, alsoHalf]

/--
error: failed to synthesize instance of type class
  BEq Frac

Hint: Adding the command `deriving instance BEq for FracMissing.Frac` may allow Lean to derive the missing instance.
-/
#guard_msgs in
#eval half == alsoHalf

end FracMissing
