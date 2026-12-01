-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RestateEven
Lesson 11-06: a course definition of "even", and `show` used to restate a goal in the words
`omega` reads. Three attempts: the goal restated after `intro`, the whole implication
restated, and a restatement that changes the claim. Which ones does Lean accept?
-/
namespace RestateEven

/-- `n` is even: dividing by 2 leaves no remainder. -/
def isEven (n : Nat) : Prop := n % 2 = 0

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  a ≥ 1
where
 a := ↑(n + 2) / 2
-/
#guard_msgs in
example (n : Nat) : isEven n → isEven (n + 2) := by
  intro h -- @at h1
  show (n + 2) % 2 = 0 -- @at h2
  omega

/-- The whole goal restated, the hypothesis included. -/
theorem even_add_two (n : Nat) : isEven n → isEven (n + 2) := by
  show n % 2 = 0 → (n + 2) % 2 = 0 -- @at w1
  omega -- @at w2

/--
error: `show` tactic failed, pattern
  n % 2 = 0 → (n + 2) % 2 = 1
is not definitionally equal to target
  isEven n → isEven (n + 2)
-/
#guard_msgs in
example (n : Nat) : isEven n → isEven (n + 2) := by
  show n % 2 = 0 → (n + 2) % 2 = 1
  omega

end RestateEven
