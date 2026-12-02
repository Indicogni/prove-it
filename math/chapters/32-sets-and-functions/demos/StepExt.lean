-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# StepExt
Lesson 32-05, the axiom table: one step of the chapter, proving two sets equal by comparing their
members (lesson 32-01). The theorem only applies `Set.ext`. Which axioms does it rest on?
-/
namespace StepExt

/-- Two sets of numbers with the same members are equal. -/
theorem same_members (s t : Set ℕ) (h : ∀ x, x ∈ s ↔ x ∈ t) : s = t :=
  Set.ext h

end StepExt
