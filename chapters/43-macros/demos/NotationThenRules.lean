-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotationThenRules
Lesson 43-02: the congruence notation of `ModNotation.lean`, then a `macro_rules` rule whose
pattern is the notation's own shape. What does `#check` print for the same text before and after
the rule, and what about a theorem stated before it? Outputs pinned with `#guard_msgs`.
-/
namespace NotationThenRules

/-- `a` and `b` leave the same remainder when divided by `n`. -/
def ModEq (n a b : Nat) : Prop := a % n = b % n

notation:50 a " ≡ " b " [MOD " n "]" => ModEq n a b

/-- info: 17 ≡ 5 [MOD 12] : Prop -/
#guard_msgs in
#check 17 ≡ 5 [MOD 12]

theorem seventeen_five : 17 ≡ 5 [MOD 12] := rfl

macro_rules
  | `($a ≡ $b [MOD $n]) => `($a % $n = $b % $n)

/-- info: 17 % 12 = 5 % 12 : Prop -/
#guard_msgs in
#check 17 ≡ 5 [MOD 12]

/-- info: NotationThenRules.seventeen_five : 17 ≡ 5 [MOD 12] -/
#guard_msgs in
#check seventeen_five

end NotationThenRules
