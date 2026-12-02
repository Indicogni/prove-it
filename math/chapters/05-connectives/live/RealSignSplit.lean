-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# RealSignSplit
The live-link item of lesson 05-03's `:::from-math` fold (AUTHORING §2.7): the sign split of
`chapters/05-connectives/examples/SignSplit.lean`, over the reals instead of the integers. The
two directions use three Mathlib order lemmas: `lt_or_gt_of_ne`, `ne_of_lt` and `ne_of_gt`.
`import Mathlib` keeps the playground link working whichever Mathlib release the playground
runs. The file is ungraded; lesson 05-03 links `ne_zero_of_cases` into the Lean playground.
-/
namespace RealSignSplit

/-- A nonzero real number is negative or positive. -/
theorem nonzero_cases (x : ℝ) (h : x ≠ 0) : x < 0 ∨ 0 < x :=
  lt_or_gt_of_ne h

/-- A real number that is negative or positive is not zero. -/
theorem ne_zero_of_cases (x : ℝ) (h : x < 0 ∨ 0 < x) : x ≠ 0 := by
  rcases h with hneg | hpos
  · exact ne_of_lt hneg
  · exact ne_of_gt hpos

end RealSignSplit
