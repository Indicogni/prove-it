-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HoleWitness
`refine ⟨?_, ?_⟩` builds the pair with both parts left open. How many goals follow, and what
does each one ask for? Then one line closes the property goal: what happens to the other one?
-/
namespace HoleWitness

theorem above_three : ∃ n : Nat, 3 < n := by
  refine ⟨?_, ?_⟩ -- @at s1 -- @safe
  case refine_2 => exact Nat.lt_add_one 3 -- @at s2 -- @safe

theorem above_three' : ∃ n : Nat, 3 < n := by
  refine ⟨4, ?_⟩ -- @at t1 -- @choice
  decide -- @at t2 -- @safe

end HoleWitness
