-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# RealAddPos
Lesson 04-03, `:::from-math` live link (optional, ungraded). The divisor-of-a-sum move over the
real numbers: `apply` with the library rule `add_pos` turns the goal `0 < a + b` into two goals,
`0 < a` and `0 < b`, in that order, one bullet each. Each `exact` checks that the goal it
closes is the one this text names.
-/
namespace RealAddPos

theorem sum_pos (a b : ℝ) (ha : 0 < a) (hb : 0 < b) : 0 < a + b := by
  apply add_pos
  · exact ha
  · exact hb

end RealAddPos
