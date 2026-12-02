-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SixteenSubsets
Lesson 34-01's worked count: the number of subsets of `Finset.range 4`, by two size lemmas and one
step of arithmetic. Before each step, predict the goal it leaves: what does each lemma replace,
and is anything left for the last line to do? The file is about one finite set; it says nothing
about `Set` or about sets that are not finite.
-/
namespace SixteenSubsets

/-- The subsets of `Finset.range 4`, counted. -/
theorem card_subsets_range_four : (Finset.range 4).powerset.card = 16 := by
  rw [Finset.card_powerset] -- @at s1
  rw [Finset.card_range] -- @at s2
  norm_num -- @at s3

end SixteenSubsets
