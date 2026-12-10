-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ImpliesAssoc
Lesson 43-02: the Boolean implication of property tests, `implies a b = !a || b`, written as an
operator `==>` twice: once declared right-associative (`infixr`), once left-associative
(`infixl`), each `local` to its own section. The same line of text, `(a ==> b ==> c) = (a && b
==> c)`, is checked by `decide` under each declaration, and each reading is printed with
`pp.notation` off. Outputs pinned with `#guard_msgs`.
-/
namespace ImpliesAssoc

/-- Boolean implication: false only when `a` is true and `b` is false. -/
def implies (a b : Bool) : Bool := !a || b

section RightAssoc

local infixr:25 " ==> " => implies

/-- info: implies a (implies b c) : Bool -/
#guard_msgs in
set_option pp.notation false in
variable (a b c : Bool) in
#check a ==> b ==> c

theorem curry_right : ∀ a b c : Bool, (a ==> b ==> c) = (a && b ==> c) := by
  decide

end RightAssoc

section LeftAssoc

local infixl:25 " ==> " => implies

/-- info: implies (implies a b) c : Bool -/
#guard_msgs in
set_option pp.notation false in
variable (a b c : Bool) in
#check a ==> b ==> c

/--
error: Tactic `decide` proved that the proposition
  ∀ (a b c : Bool), (a ==> b ==> c) = (a && b ==> c)
is false
-/
#guard_msgs in
theorem curry_left : ∀ a b c : Bool, (a ==> b ==> c) = (a && b ==> c) := by
  decide

end LeftAssoc

end ImpliesAssoc
