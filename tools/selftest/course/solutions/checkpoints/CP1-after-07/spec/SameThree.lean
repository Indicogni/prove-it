-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SameThree
Selftest checkpoint part: a rewrite at a hypothesis (07-03, off the Essentials path, on every path through CP1).
-/
namespace SameThree

-- >>> GAP g1 (core): prove it
theorem same_three (a b : Nat) (h : a = b) (h2 : a = 3) : b = 3 := by
  rw [h] at h2
  exact h2
-- <<< GAP g1

/-- The hypotheses can be satisfied. -/
theorem same_three_sat : ∃ a b : Nat, a = b ∧ a = 3 := ⟨3, 3, rfl, rfl⟩

end SameThree
