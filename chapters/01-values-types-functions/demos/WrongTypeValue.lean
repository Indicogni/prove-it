-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrongTypeValue
Lesson 01-02: two values written with a type they cannot have, a negative natural number and a
number used as text. Does Lean convert them, or refuse? Read what it says about each.
-/
namespace WrongTypeValue

/--
error: failed to synthesize instance of type class
  Neg Nat

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#check (-3 : Nat)

/--
error: failed to synthesize instance of type class
  OfNat String 5
numerals are polymorphic in Lean, but the numeral `5` cannot be used in a context where the expected type is
  String
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#check (5 : String)

end WrongTypeValue
