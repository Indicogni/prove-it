-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SearchFailsOnVariant
Lesson 30-03: the chapter's inequality with its left side written in another order. Mathlib has
a lemma for the claim. Does the search find it?
-/
namespace SearchFailsOnVariant

theorem two_mul_le_reordered (a b : ℝ) : a * b * 2 ≤ a ^ 2 + b ^ 2 := by
  exact?

end SearchFailsOnVariant
