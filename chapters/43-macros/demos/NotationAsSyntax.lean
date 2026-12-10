-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotationAsSyntax
Lesson 43-02: the congruence of `ModNotation.lean`, declared without `notation`: a `syntax`
line for its shape, at level 50 with slots at level 51, and a `macro_rules` rule for its
meaning. How does Lean print a statement written with it, with and without `pp.notation`?
Outputs pinned with `#guard_msgs`.
-/
namespace NotationAsSyntax

/-- `a` and `b` leave the same remainder when divided by `n`. -/
def ModEq (n a b : Nat) : Prop := a % n = b % n

syntax:50 term:51 " ≡ " term:51 " [MOD " term "]" : term

macro_rules
  | `($a ≡ $b [MOD $n]) => `(ModEq $n $a $b)

/-- info: ModEq 12 17 5 : Prop -/
#guard_msgs in
#check 17 ≡ 5 [MOD 12]

/-- info: ModEq 12 17 5 : Prop -/
#guard_msgs in
set_option pp.notation false in
#check 17 ≡ 5 [MOD 12]

/-- info: ModEq 12 (HAdd.hAdd 10 7) 5 : Prop -/
#guard_msgs in
set_option pp.notation false in
#check 10 + 7 ≡ 5 [MOD 12]

end NotationAsSyntax
