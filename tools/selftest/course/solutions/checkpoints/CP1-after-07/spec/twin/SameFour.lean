-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SameFour
Selftest checkpoint twin: the same move in another value.
-/
namespace SameFour

-- >>> GAP g1 (core): prove it
theorem same_four (a b : Nat) (h : a = b) (h2 : a = 4) : b = 4 := by
  rw [h] at h2
  exact h2
-- <<< GAP g1

/-- The hypotheses can be satisfied. -/
theorem same_four_sat : ∃ a b : Nat, a = b ∧ a = 4 := ⟨4, 4, rfl, rfl⟩

end SameFour
