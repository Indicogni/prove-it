-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvenStep
Lesson 03-02, for a fold. The proof `fun h => h` hands back what it is given. It proves that a
number plus two is even when the number is. Does the same proof work when the two is written
first? Check the file and read the message.
-/
namespace EvenStep

/-- `IsEven n` states that `n` is even. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

theorem even_add_two (n : Nat) : IsEven n → IsEven (n + 2) := fun h => h

theorem even_two_add (n : Nat) : IsEven n → IsEven (2 + n) := fun h => h

end EvenStep
