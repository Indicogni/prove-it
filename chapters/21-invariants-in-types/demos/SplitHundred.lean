-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SplitHundred
Lesson 21-04, IN YOUR EDITOR. `examples/CanarySplit.lean` with one edit: the shares of `Split` now
add up to 100 instead of 10000, and nothing else changed. Which declarations does Lean refuse,
and does `canary_le` still build?
-/
namespace SplitHundred

/-- A traffic split, edited: the shares now add up to 100. -/
structure Split where
  stable : Nat
  canary : Nat
  total : stable + canary = 100

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  0 ≤ a ≤ 10000
where
 a := ↑(10000 - c)
-/
#guard_msgs in
def Split.ofCanary? (c : Nat) : Option Split :=
  if h : c ≤ 10000 then some { stable := 10000 - c, canary := c, total := by omega } else none

/--
error: Tactic `decide` proved that the proposition
  10000 + 0 = 100
is false
-/
#guard_msgs in
def Split.rollback : Split := { stable := 10000, canary := 0, total := by decide }

theorem canary_le (s : Split) : s.canary ≤ 10000 := by
  have := s.total
  omega

end SplitHundred
