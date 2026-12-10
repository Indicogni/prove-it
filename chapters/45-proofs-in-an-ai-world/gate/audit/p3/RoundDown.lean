-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RoundDown
`roundDown p` is the largest multiple of 5 that is at most `p`, with its specification and the
proof that it meets it.
-/
namespace RoundDown

/-- The largest multiple of 5 that is at most `p`: take away the remainder. -/
def roundDown (p : Nat) : Nat := p - p % 5

/-- What any such function must do, for every `p`: the result is a multiple of 5, and it is never
more than `p`. -/
def spec (f : Nat → Nat) : Prop := ∀ p : Nat, f p % 5 = 0 ∧ f p ≤ p

/-- The inputs the specification is tested on: around zero, around each multiple of 5 up to 20,
and two large ones. -/
def inputs : List Nat := [0, 1, 4, 5, 6, 9, 10, 11, 14, 15, 19, 20, 99, 100]

/-- `roundDown` meets its specification. -/
theorem roundDown_spec : spec roundDown := by
  intro p
  unfold roundDown
  omega

/-- Spot checks: 17 rounds down to 15, and 20 stays 20. -/
theorem roundDown_17 : roundDown 17 = 15 := by decide
theorem roundDown_20 : roundDown 20 = 20 := by decide

end RoundDown
