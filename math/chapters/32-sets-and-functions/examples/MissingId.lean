-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# MissingId
Lesson 32-04, the missing id. `f` gives each record an id number, and no record gets the number
`n`. So `n` is not in the range of `f`. What does `contrapose! h` turn this goal into?
-/
namespace MissingId

/-- If no record gets the id `n`, then `n` is not in the range of `f`. -/
theorem not_in_range {α : Type} (f : α → ℕ) (n : ℕ) (h : ∀ a, f a ≠ n) : n ∉ Set.range f := by
  contrapose! h -- @at m1
  exact h -- @at m2

end MissingId
