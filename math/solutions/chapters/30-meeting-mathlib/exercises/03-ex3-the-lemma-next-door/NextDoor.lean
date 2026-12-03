-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# NextDoor
Stretch item for lesson 30-03. The `≤` version of a fact whose `<` version you have a card for.
Mathlib states both, in the same file; where is the `≤` one, and does it fit this goal as written?
-/
namespace NextDoor

/-- A product of two real numbers is at most 0 exactly when the factors have opposite signs,
with the case "first factor at most 0" written first. -/
theorem prod_nonpos_iff (a b : ℝ) : a * b ≤ 0 ↔ a ≤ 0 ∧ 0 ≤ b ∨ 0 ≤ a ∧ b ≤ 0 := by
  -- >>> GAP g1 (stretch): find the `≤` neighbour of `mul_neg_iff`, then make the goal fit it.
  rw [or_comm]
  exact mul_nonpos_iff
  -- <<< GAP g1

end NextDoor
