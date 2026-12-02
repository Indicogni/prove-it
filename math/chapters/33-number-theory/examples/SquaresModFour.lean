-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SquaresModFour
Lesson 33-04's squares mod 4. `ZMod 4` has four elements, so a claim about every square in it is
four checks. Which tool runs those checks, and why can it run them here?
-/
namespace SquaresModFour

/-- Every square in `ZMod 4` is 0 or 1. -/
theorem sq_zmod_four : ∀ x : ZMod 4, x ^ 2 = 0 ∨ x ^ 2 = 1 := by
  decide -- @at z1

end SquaresModFour
