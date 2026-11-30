-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AndPick
Warm-up 05-01-ex1. A worked proof (`and_swap`) takes a conjunction apart with `obtain` and builds
a new pair; the faded proof (`and_pick`) does the same with a conjunction of three parts, of which
the goal needs two. Only `∧` and `→` appear.
-/
namespace AndPick

/-- Worked proof: swap the two sides of a conjunction. Read it before the next theorem. -/
theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  intro h
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩

/-- `p ∧ q ∧ r` is read `p ∧ (q ∧ r)`; the pattern `⟨hp, _, hr⟩` takes all three parts out and
throws the middle one away. -/
theorem and_pick (p q r : Prop) : p ∧ q ∧ r → r ∧ p := by
  intro h
  obtain ⟨hp, _, hr⟩ := h
  -- >>> GAP g1 (warm-up): build the pair the goal asks for, from two of the three halves.
  exact ⟨hr, hp⟩
  -- <<< GAP g1

end AndPick
