-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# NotSurjective
Lesson 32-04: what "`f` is not surjective" says once the negation is pushed all the way in. Read
the goal before and after `push Not`. Which quantifiers changed, and where did the `¬` end up?
-/
namespace NotSurjective

/-- `f` is not surjective exactly when some `b` is missed by every `a`. -/
theorem not_surj_iff {α β : Type} (f : α → β) :
    ¬Function.Surjective f ↔ ∃ b, ∀ a, f a ≠ b := by
  unfold Function.Surjective -- @at n1
  push Not -- @at n2
  rfl -- @at n3

end NotSurjective
