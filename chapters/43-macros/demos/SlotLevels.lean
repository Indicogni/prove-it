-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SlotLevels
Lesson 43-02: Boolean implication given an operator three ways, each in its own section: with
`infixl:25`, and with `notation` lines that write a level on each slot by hand. Which ones group
`a ==> b ==> c` the same way? Outputs pinned with `#guard_msgs`.
-/
namespace SlotLevels

/-- Boolean implication: false only when `a` is true and `b` is false. -/
def implies (a b : Bool) : Bool := !a || b

section
local infixl:25 " ==> " => implies

/-- info: fun a b c => implies (implies a b) c : Bool → Bool → Bool → Bool -/
#guard_msgs in
set_option pp.notation false in
#check fun (a b c : Bool) => a ==> b ==> c
end

section
local notation:25 a:25 " ==> " b:26 => implies a b

/-- info: fun a b c => implies (implies a b) c : Bool → Bool → Bool → Bool -/
#guard_msgs in
set_option pp.notation false in
#check fun (a b c : Bool) => a ==> b ==> c
end

section
local notation:25 a:26 " ==> " b:25 => implies a b

/-- info: fun a b c => implies a (implies b c) : Bool → Bool → Bool → Bool -/
#guard_msgs in
set_option pp.notation false in
#check fun (a b c : Bool) => a ==> b ==> c
end

end SlotLevels
