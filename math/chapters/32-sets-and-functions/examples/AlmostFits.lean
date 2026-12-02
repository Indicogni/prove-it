-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# AlmostFits
Lesson 32-03: two more ways to use a fact that almost fits the goal. `convert_to` states the goal
you would rather have; `congr!` strips equal outer layers off an equation. What is left to prove
after each?
-/
namespace AlmostFits

/-- The goal of the lab, by restating it first. -/
theorem double_mem (s : Set ℕ) (x : ℕ) (hx : x ∈ s) : x * 2 ∈ (fun n => 2 * n) '' s := by
  convert_to 2 * x ∈ (fun n => 2 * n) '' s using 1 -- @at a1
  · exact Nat.mul_comm x 2
  · exact ⟨x, hx, rfl⟩

/-- Two images under the same map, of sets that are equal for a reason of their own. -/
theorem image_inter_swap {α β : Type*} (f : α → β) (s t : Set α) :
    f '' (s ∩ t) = f '' (t ∩ s) := by
  congr! 1 -- @at a2
  exact Set.inter_comm s t

end AlmostFits
