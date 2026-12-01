-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SorrySpreads
Lesson 03-03. Three theorems about even numbers. One of them has `sorry` for a proof; the others
are proved from it, or from nothing. Check the file: which lines get a warning? Then read what
the last command says `even_twelve` rests on.
-/
namespace SorrySpreads

/-- `IsEven n` states that `n` is even. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

theorem even_add_two (n : Nat) : IsEven n → IsEven (n + 2) := fun h => h

theorem even_ten : IsEven 10 := sorry

theorem even_twelve : IsEven 12 := even_add_two 10 even_ten

/-- info: 'SorrySpreads.even_ten' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms even_ten

/-- info: 'SorrySpreads.even_twelve' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms even_twelve

/-- info: 'SorrySpreads.even_add_two' does not depend on any axioms -/
#guard_msgs in
#print axioms even_add_two

end SorrySpreads
