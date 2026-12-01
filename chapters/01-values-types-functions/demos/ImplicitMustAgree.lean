-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ImplicitMustAgree
Lesson 01-04: `firstOf x y` returns `x`, and both arguments have the same type `α`. What happens
when the two arguments are a number and a piece of text?
-/
namespace ImplicitMustAgree

/-- The first of two values of the same type `α`. The second is ignored. -/
def firstOf {α : Type} (x _ : α) : α := x

/-- info: 1 -/
#guard_msgs in
#eval firstOf 1 2

/-- info: "one" -/
#guard_msgs in
#eval firstOf "one" "two"

/--
error: failed to synthesize instance of type class
  OfNat String 1
numerals are polymorphic in Lean, but the numeral `1` cannot be used in a context where the expected type is
  String
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#eval firstOf 1 "one"

end ImplicitMustAgree
