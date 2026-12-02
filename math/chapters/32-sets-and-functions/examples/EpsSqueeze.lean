-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Common
import Mathlib.Tactic.Linarith
import Mathlib.Basic.Real.Basic
/-!
# EpsSqueeze
Lesson 32-04, the ε squeeze. A real number that is at most every positive `ε` is at most `0`.
Going forward from `h` gives nothing to work with: which `ε` would you pick? What does the goal
look like after `contrapose! h`?
-/
namespace EpsSqueeze

/-- A real number at most every positive `ε` is at most `0`. -/
theorem le_zero_of_forall (x : ℝ) (h : ∀ ε > 0, x ≤ ε) : x ≤ 0 := by
  contrapose! h -- @at e1
  exact ⟨x / 2, by linarith, by linarith⟩ -- @at e2

end EpsSqueeze
