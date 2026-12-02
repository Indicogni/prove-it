-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SubsetCounts
Warm-up for lesson 34-01. Two size questions about finite sets of natural numbers, each answered
by a size lemma from the lesson: how many subsets `Finset.range 12` has, and why the size of
`{0, 2, 4}` is at most the size of `Finset.range 5`. Nothing here is about `Set`.
-/
namespace SubsetCounts

/-- The number of subsets of `Finset.range 12`. -/
theorem card_subsets_range_twelve : (Finset.range 12).powerset.card = 4096 := by
  -- >>> GAP g1 (warm-up): the number of subsets of `Finset.range 12`.
  rw [Finset.card_powerset, Finset.card_range]
  norm_num
  -- <<< GAP g1

/-- The size of `{0, 2, 4}` is at most the size of `Finset.range 5`. -/
theorem evens_le_range : ({0, 2, 4} : Finset ℕ).card ≤ (Finset.range 5).card := by
  -- >>> GAP g2 (warm-up): the size of `{0, 2, 4}` is at most the size of `Finset.range 5`.
  apply Finset.card_le_card
  decide
  -- <<< GAP g2

end SubsetCounts
