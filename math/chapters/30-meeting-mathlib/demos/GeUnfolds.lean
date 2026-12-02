-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# GeUnfolds
Lesson 30-05: a goal written with `≥`, and the lemma `sub_nonneg`, whose statement is written
with `≤`. `rw [sub_nonneg]` refuses this goal (`demos/HiddenDifferences.lean`). Does `exact`?
And does `rfl`, which also unfolds definitions, see that a cast of a product is a product of casts?
-/
namespace GeUnfolds

/-- `a - b ≥ 0` and `0 ≤ a - b` are the same proposition, by unfolding `≥`. -/
example (a b : ℝ) : (a - b ≥ 0) = (0 ≤ a - b) := rfl

example (a b : ℝ) (h : b ≤ a) : a - b ≥ 0 := by
  exact sub_nonneg.mpr h

-- Does unfolding definitions turn the cast of a product into the product of the casts?
/--
error: Type mismatch
  rfl
has type
  ?m.11 = ?m.11
but is expected to have type
  ↑(m * n) = ↑m * ↑n
-/
#guard_msgs in
example (m n : ℕ) : ((m * n : ℕ) : ℝ) = (m : ℝ) * n := rfl

end GeUnfolds
