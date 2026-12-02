-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# RangeFourLe
Read-the-state item 34-01-st. `demos/WrongSubsetAttempt.lean` holds a teammate's proof that the
size of `Finset.range 4` is at most the size of `{1, 2, 3, 4}`, and it stops. Prove the same
statement here by a route that does not need one set inside the other. Two concrete finite sets of
natural numbers; nothing more general.
-/
namespace RangeFourLe

/-- The teammate's statement: the size of `Finset.range 4` is at most the size of `{1, 2, 3, 4}`. -/
theorem range_four_le : (Finset.range 4).card ≤ ({1, 2, 3, 4} : Finset ℕ).card := by
  -- >>> GAP g1 (read-state): compare the two sizes as numbers, not the two sets.
  rw [Finset.card_range]
  decide
  -- <<< GAP g1

end RangeFourLe
