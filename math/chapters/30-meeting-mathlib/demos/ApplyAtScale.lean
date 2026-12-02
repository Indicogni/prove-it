-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ApplyAtScale
Lesson 30-03: `apply?` on the reordered inequality. It lists lemmas whose conclusion fits the
goal and the goals each one leaves. Is the goal a suggestion leaves easier than the one you had?
-/
namespace ApplyAtScale

/--
info: Try this:
  [apply] refine Real.exp_le_exp.mp ?_
  -- Remaining subgoals:
  -- ⊢ Real.exp (a * b * 2) ≤ Real.exp (a ^ 2 + b ^ 2)
---
info: Try this:
  [apply] refine (Real.log_le_log_iff ?_ ?_).mp ?_
  -- Remaining subgoals:
  -- ⊢ 0 < a * b * 2
  -- ⊢ 0 < a ^ 2 + b ^ 2
  -- ⊢ Real.log (a * b * 2) ≤ Real.log (a ^ 2 + b ^ 2)
-/
#guard_msgs (substring := true) in
example (a b : ℝ) : a * b * 2 ≤ a ^ 2 + b ^ 2 := by
  apply?

end ApplyAtScale
