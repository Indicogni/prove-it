-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SlotByName
Read-the-state item 30-04-st. An instance argument is a value, and you may pass it yourself. Here
the two-squares lemma is applied over the rational numbers `ℚ` with every slot written out, and
one slot is yours to fill with the declaration that instance search finds for it.
-/
namespace SlotByName

/-- The two-squares inequality over `ℚ`, with the `LinearOrder ℚ` slot filled by name. -/
theorem two_squares_by_name (p q : ℚ) : 2 * p * q ≤ p ^ 2 + q ^ 2 := by
  -- >>> GAP g1 (read-state): fill the second slot with the declaration `#synth` names for it.
  exact @two_mul_le_add_sq ℚ _ Rat.linearOrder _ _ _ _ p q
  -- <<< GAP g1

end SlotByName
