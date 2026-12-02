-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ReorderedGoal
Read-the-state item for lesson 30-03. A teammate rewrote the reordered inequality with
`rw [mul_comm a b]`, ran `exact?` again, and it failed again (`demos/SwapNamed.lean`). This file
starts from the goal their rewrite left. How far is it from the lemma's shape?
-/
namespace ReorderedGoal

/-- The two-squares inequality with the product written `b * a * 2`. -/
theorem two_mul_swapped (a b : ℝ) : b * a * 2 ≤ a ^ 2 + b ^ 2 := by
  -- >>> GAP g1 (read-state): restate the goal in the lemma's shape, then apply the lemma.
  sorry -- GAP
  -- <<< GAP g1

end ReorderedGoal
