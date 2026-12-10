-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ModNotation
Lesson 43-02: congruence modulo `n` as a definition, `ModEq n a b`, and the notation
`a ≡ b [MOD n]` for it at precedence 50, the level of `=`. How Lean prints statements written
with it, with and without `pp.notation`, and how it reads `10 + 7 ≡ 5 [MOD 12]`. Outputs pinned
with `#guard_msgs`.
-/
namespace ModNotation

/-- `a` and `b` leave the same remainder when divided by `n`. -/
def ModEq (n a b : Nat) : Prop := a % n = b % n

notation:50 a " ≡ " b " [MOD " n "]" => ModEq n a b

/-- info: 17 ≡ 5 [MOD 12] : Prop -/
#guard_msgs in
#check 17 ≡ 5 [MOD 12]

/-- info: ModEq 12 17 5 : Prop -/
#guard_msgs in
set_option pp.notation false in
#check 17 ≡ 5 [MOD 12]

/-- info: 10 + 7 ≡ 5 [MOD 12] : Prop -/
#guard_msgs in
#check 10 + 7 ≡ 5 [MOD 12]

/-- info: ModEq 12 (HAdd.hAdd 10 7) 5 : Prop -/
#guard_msgs in
set_option pp.notation false in
#check 10 + 7 ≡ 5 [MOD 12]

theorem seventeen_five : 17 ≡ 5 [MOD 12] := rfl

/-- info: ModNotation.seventeen_five : 17 ≡ 5 [MOD 12] -/
#guard_msgs in
#check seventeen_five

end ModNotation
