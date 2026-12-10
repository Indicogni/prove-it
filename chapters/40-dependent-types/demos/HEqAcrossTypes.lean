-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HEqAcrossTypes
Lesson 40-04, deeper fold. `HEq` accepts two values of any two types. Is `HEq (3 : Nat) true` a
proposition Lean accepts, and can `cases` take apart a hypothesis that says it?
-/
namespace HEqAcrossTypes

/-- info: 3 ≍ true : Prop -/
#guard_msgs in
#check HEq (3 : Nat) true

/--
error: Dependent elimination failed: Failed to solve equation
  Bool = Nat
-/
#guard_msgs in
example (h : HEq (3 : Nat) true) : False := by
  cases h

end HEqAcrossTypes
