-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NumeralTypes
Lesson 01-02: `#check` prints the type Lean gives an expression. What type does a bare numeral
get? A numeral with a minus sign? A piece of text, a truth value, a number with a decimal point?
-/
namespace NumeralTypes

/-- info: 5 : Nat -/
#guard_msgs in
#check 5

/-- info: 5 : Int -/
#guard_msgs in
#check (5 : Int)

/-- info: -5 : Int -/
#guard_msgs in
#check -5

/-- info: "Prove It" : String -/
#guard_msgs in
#check "Prove It"

/-- info: Bool.true : Bool -/
#guard_msgs in
#check true

/-- info: 2.5 : Float -/
#guard_msgs in
#check 2.5

end NumeralTypes
