-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# ExactVersusTauto
Lesson 32-02: one goal, two moves. A point of `s ∩ t` is a point of `t ∩ s`. An anonymous
constructor checked against the goal succeeds; `tauto` fails. Which of the two reads the
definition of `∩`?
-/
namespace ExactVersusTauto

variable {α : Type*} (s t : Set α) (x : α)

/-- A term checked against the goal: Lean unfolds both memberships while it checks. -/
theorem swap_by_term (h : x ∈ s ∩ t) : x ∈ t ∩ s := ⟨h.2, h.1⟩

/--
error: Tactic `tauto` failed

α : Type u_1
s t : Set α
x : α
h : x ∈ s ∩ t
⊢ x ∈ t ∩ s
-/
#guard_msgs in
example (h : x ∈ s ∩ t) : x ∈ t ∩ s := by
  tauto

end ExactVersusTauto
