-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotationIsAMacro
Lesson 43-02: the same congruence written as a notation with no definition behind it: the
right-hand side is the equation `a % n = b % n` itself. How `#check` prints a statement written
with it. Outputs pinned with `#guard_msgs`.
-/
namespace NotationIsAMacro

notation:50 a " ≡ " b " [MOD " n "]" => a % n = b % n

/-- info: 17 % 12 = 5 % 12 : Prop -/
#guard_msgs in
#check 17 ≡ 5 [MOD 12]

theorem seventeen_five : 17 ≡ 5 [MOD 12] := rfl

/-- info: NotationIsAMacro.seventeen_five : 17 % 12 = 5 % 12 -/
#guard_msgs in
#check seventeen_five

end NotationIsAMacro
