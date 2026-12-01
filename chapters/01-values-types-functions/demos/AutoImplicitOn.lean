-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# AutoImplicitOn
Lessons 01-04 and 01-00: the `firstOf` of 01-04's commit b, written with the option `autoImplicit`
turned on, as plain Lean has it, and with its slip: the second argument's type is typed `a`, not
`α`. Does Lean notice? What type does `firstOf` get, and does the mixed call still fail? Then a
second slip, `Lst Nat` for `List Nat`, with `relaxedAutoImplicit` on as well. Read-only: the
course keeps both options off everywhere else.
-/
namespace AutoImplicitOn

set_option autoImplicit true in
/-- Meant: the first of two values of the same type. The slip: `a` where `α` was meant. -/
def firstOf {α : Type} (x : α) (_ : a) : α := x

/-- info: @firstOf : {a : Sort u_1} → {α : Type} → α → a → α -/
#guard_msgs in
#check @firstOf

/-- info: 1 -/
#guard_msgs in
#eval firstOf 1 "one"

/--
error: Function expected at
  Lst
but this term has type
  ?m.1

Note: Expected a function because this term is being applied to the argument
  Nat

Hint: The identifier `Lst` is unknown, and Lean's `autoImplicit` option causes an unknown identifier to be treated as an implicitly bound variable with an unknown type. However, the unknown type cannot be a function, and a function is what Lean expects here. This is often the result of a typo or a missing `import` or `open` statement.
-/
#guard_msgs in
set_option autoImplicit true in
set_option relaxedAutoImplicit true in
def countItems (_ : Lst Nat) : Nat := 0

end AutoImplicitOn
