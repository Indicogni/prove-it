-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CalcLayout
Two questions about `calc` for lesson 07-05. First, a complete `calc` written as a term, with no
`by`: each link's reason is itself a proof term. Second, one rule cited twice in a rewrite list:
what does the goal look like after the first use, and why is a second use needed?
-/
namespace CalcLayout

/-- Three links, each with a term as its reason: a library equation applied to its arguments,
and a hypothesis. -/
theorem term_chain (a b c : Nat) (h : b + a = c) : a + b + 0 = c :=
  calc a + b + 0 = a + b := Nat.add_zero (a + b)
    _ = b + a := Nat.add_comm a b
    _ = c := h

/-- The second link of the square of a sum, one rewrite at a time. -/
theorem spread_twice (a b : Nat) :
    a * (a + b) + b * (a + b) = (a * a + a * b) + (b * a + b * b) := by
  rw [Nat.mul_add] -- @at s1 -- @safe
  rw [Nat.mul_add] -- @at s2 -- @safe

end CalcLayout
