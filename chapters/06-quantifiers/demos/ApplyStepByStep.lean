-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ApplyStepByStep
`h` claims that no odd number is a multiple of 3, and `odd9` and `three9` are two facts about 9.
Apply `h` one argument at a time. What is the type after each application?
-/
namespace ApplyStepByStep

variable (h : ∀ n : Nat, n % 2 = 1 → ¬ n % 3 = 0) (odd9 : 9 % 2 = 1) (three9 : 9 % 3 = 0)

/-- info: h : ∀ (n : Nat), n % 2 = 1 → ¬n % 3 = 0 -/
#guard_msgs in
#check h

/-- info: h 9 : 9 % 2 = 1 → ¬9 % 3 = 0 -/
#guard_msgs in
#check h 9

/-- info: h 9 odd9 : ¬9 % 3 = 0 -/
#guard_msgs in
#check h 9 odd9

/-- info: h 9 odd9 three9 : False -/
#guard_msgs in
#check h 9 odd9 three9

end ApplyStepByStep
