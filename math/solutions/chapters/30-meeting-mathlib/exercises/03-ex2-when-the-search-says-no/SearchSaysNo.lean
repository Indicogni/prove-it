-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SearchSaysNo
Core item for lesson 30-03. Two true statements on which `exact?` reports that it could not close
the goal (`demos/SearchFailsAsWritten.lean` pins both failures). The lemma is the chapter's
`two_mul_le_add_sq`. What has to change in each goal before the lemma fits it as written?
-/
namespace SearchSaysNo

/-- The two-squares inequality with the squares added in the other order. -/
theorem two_mul_le_swapped (a b : ℝ) : 2 * a * b ≤ b ^ 2 + a ^ 2 := by
  -- >>> GAP g1 (core): restate the goal in the lemma's shape, then apply the lemma.
  rw [add_comm]
  exact two_mul_le_add_sq a b
  -- <<< GAP g1

/-- The two-squares inequality with the factor 2 next to `b`, inside the product. -/
theorem inner_two (a b : ℝ) : a * (2 * b) ≤ a ^ 2 + b ^ 2 := by
  -- >>> GAP g2 (core): restate the goal in the lemma's shape, then apply the lemma.
  rw [mul_left_comm, ← mul_assoc]
  exact two_mul_le_add_sq a b
  -- <<< GAP g2

end SearchSaysNo
