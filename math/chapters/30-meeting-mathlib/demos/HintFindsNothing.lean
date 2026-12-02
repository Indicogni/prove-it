-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# HintFindsNothing
Lesson 30-03: `hint` on the reordered inequality, where no tactic in its list closes the goal.
What does the report look like without a marked line, and what does Lean say about the
declaration afterwards?
-/
namespace HintFindsNothing

/--
info: Try these:
  [apply] field_simp
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] field_simp
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] norm_num
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] noncomm_ring
  Remaining subgoals:
  ⊢ 2 • (a * b) ≤ a * a + b * b
  [apply] ring_nf
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] abel_nf
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] group
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
---
warning: declaration uses `sorry`
-/
#guard_msgs (whitespace := lax) in
example (a b : ℝ) : a * b * 2 ≤ a ^ 2 + b ^ 2 := by
  hint

end HintFindsNothing
