-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# RangeSubset
Lesson 34-01: one size compared with another, without counting either. The lemma
`Finset.card_le_card` turns a question about sizes into a question about membership. What is the
goal after `apply`, and why can `decide` settle it here? The file compares two concrete finite
sets of natural numbers and nothing else.
-/
namespace RangeSubset

/-- The size of `Finset.range 3` is at most the size of a set that contains it. -/
theorem range_three_le : (Finset.range 3).card ≤ ({0, 1, 2, 7} : Finset ℕ).card := by
  apply Finset.card_le_card -- @at r1
  decide -- @at r2

end RangeSubset
