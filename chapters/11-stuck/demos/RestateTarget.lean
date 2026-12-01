-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RestateTarget
Lesson 11-06: a course definition of "even", and `show` used after `intro` to restate only the
target. What does `omega` see in the hypothesis?
-/
namespace RestateTarget

/-- `n` is even: dividing by 2 leaves no remainder. -/
def isEven (n : Nat) : Prop := n % 2 = 0

/-- Adding 2 keeps a number even. -/
theorem even_add_two (n : Nat) : isEven n → isEven (n + 2) := by
  intro h
  show (n + 2) % 2 = 0
  omega

end RestateTarget
