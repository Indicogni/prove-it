-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NumeralsOfNat
What type does a bare numeral get? And what does the numeral `7` mean in a type of remainders
modulo 5, before and after the type says how to read numerals?
-/
namespace NumeralsOfNat

/-- info: 2 : Nat -/
#guard_msgs in
#check 2

/-- info: 0 -/
#guard_msgs in
#eval 2 - 3

/-- info: -1 -/
#guard_msgs in
#eval (2 - 3 : Int)

/-- info: instOfNatNat 7 -/
#guard_msgs in
#synth OfNat Nat 7

/-- A remainder modulo 5, stored as a natural number. -/
structure Mod5 where
  val : Nat
  deriving Repr

/--
error: failed to synthesize instance of type class
  OfNat Mod5 7
numerals are polymorphic in Lean, but the numeral `7` cannot be used in a context where the expected type is
  Mod5
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#check (7 : Mod5)

/-- How to read a numeral `n` as a `Mod5`: keep its remainder after division by 5. -/
instance (n : Nat) : OfNat Mod5 n where
  ofNat := ⟨n % 5⟩

/-- Addition of remainders: add, then keep the remainder. -/
instance : Add Mod5 where
  add a b := ⟨(a.val + b.val) % 5⟩

/-- Multiplication of remainders: multiply, then keep the remainder. -/
instance : Mul Mod5 where
  mul a b := ⟨(a.val * b.val) % 5⟩

/-- info: { val := 2 } -/
#guard_msgs in
#eval (7 : Mod5)

/-- info: { val := 2 } -/
#guard_msgs in
#eval (3 : Mod5) * 4

/-- info: { val := 3 } -/
#guard_msgs in
#eval (4 : Mod5) + 4

#eval (3 : Mod5) * 4 -- @at threeTimesFour

end NumeralsOfNat
