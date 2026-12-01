-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HoleRepaired
Lesson 03-03's worked file: the even chain of `demos/SorrySpreads.lean` with its hole filled.
`even_ten` now has a proof, and `even_twelve` is built on it with `_` where a number goes. What
number does Lean put there, and what does `even_twelve` rest on now? Parity only: `IsEven` is the
chapter's own statement, not a library one.
-/
namespace HoleRepaired

/-- `IsEven n` states that `n` is even: a statement, which may or may not have a proof. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

/-- The theorem the chapter keeps reusing: adding 2 to an even number gives an even number. -/
theorem even_add_two (n : Nat) : IsEven n → IsEven (n + 2) := fun h => h

/-- 10 is even, with a real proof where `demos/SorrySpreads.lean` has `sorry`. -/
theorem even_ten : IsEven 10 := by
  trivial -- @at h1 -- @safe

/-- 12 is even, built on `even_ten`. The `_` is the number `n` of `even_add_two`. -/
theorem even_twelve : IsEven 12 := even_add_two _ even_ten

-- `#check` prints the same term with the hole filled in, and its type before Lean computes 10 + 2.
/-- info: even_add_two 10 even_ten : IsEven (10 + 2) -/
#guard_msgs in
#check (even_add_two _ even_ten : IsEven 12)

/-- info: 'HoleRepaired.even_twelve' does not depend on any axioms -/
#guard_msgs in
#print axioms even_twelve

end HoleRepaired
