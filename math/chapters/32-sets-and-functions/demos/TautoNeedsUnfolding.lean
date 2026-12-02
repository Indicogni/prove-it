-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# TautoNeedsUnfolding
Lesson 32-02: `tauto` on one law of set algebra, three times. First on the equation of sets as
stated, then after `ext x`, then after the membership lemmas have rewritten each `∈`. Before you
read each pinned message, predict whether `tauto` succeeds there, and why.
-/
namespace TautoNeedsUnfolding

variable {α : Type*} (s t u : Set α)

/--
error: Tactic `tauto` failed

α : Type u_1
s t u : Set α
⊢ s ∩ (t ∪ u) = s ∩ t ∪ s ∩ u
-/
#guard_msgs in
example : s ∩ (t ∪ u) = (s ∩ t) ∪ (s ∩ u) := by
  tauto

/--
error: Tactic `tauto` failed

α : Type u_1
s t u : Set α
x : α
⊢ x ∈ s ∩ (t ∪ u) ↔ x ∈ s ∩ t ∪ s ∩ u
-/
#guard_msgs in
example : s ∩ (t ∪ u) = (s ∩ t) ∪ (s ∩ u) := by
  ext x
  tauto

/-- Intersection distributes over union. -/
theorem inter_union_distrib : s ∩ (t ∪ u) = (s ∩ t) ∪ (s ∩ u) := by
  ext x -- @at t1
  simp only [Set.mem_inter_iff, Set.mem_union] -- @at t2
  tauto -- @at t3

end TautoNeedsUnfolding
