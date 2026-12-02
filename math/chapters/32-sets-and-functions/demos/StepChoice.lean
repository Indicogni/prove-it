-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# StepChoice
Lesson 32-05, the axiom table: one step of the chapter, a right inverse of a surjection, by choice
(lesson 32-04). The theorem only applies the library's version. Which axioms does it rest on?
-/
namespace StepChoice

/-- A surjective map on the natural numbers has a right inverse. -/
theorem has_back (f : ℕ → ℕ) (hf : Function.Surjective f) : Function.HasRightInverse f :=
  hf.hasRightInverse

end StepChoice
