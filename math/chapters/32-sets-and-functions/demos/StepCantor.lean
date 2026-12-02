-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# StepCantor
Lesson 32-05, the axiom table: one step of the chapter, Cantor's theorem (lesson 32-03), used once.
The map that sends each number to the set holding only that number misses some set. Which axioms
does it rest on?
-/
namespace StepCantor

/-- Sending each number `n` to the set `{n}` does not reach every set of numbers. -/
theorem singletons_miss : ¬ Function.Surjective (fun n : ℕ => ({n} : Set ℕ)) :=
  Function.cantor_surjective _

end StepCantor
