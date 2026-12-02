-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# TwoSquaresHook
The chapter's opening question. An inequality from school algebra, stated over the real numbers
in a file that imports Mathlib. Mathlib already proves it under some name. How would you find
that name, and how would you check that the name means what you think?
-/
namespace TwoSquaresHook

theorem two_squares (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  sorry

end TwoSquaresHook
