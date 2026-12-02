-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ReadingVariables
Lesson 30-01: the binder lines that open many Mathlib files, `variable {G : Type*} [Group G]`.
Two small theorems are stated under such lines. What does `#check` say each theorem takes as
arguments, and where did `Type*` and `Sort*` go?
-/
namespace ReadingVariables

section
variable {G : Type*} [Group G]

theorem mul_inv_here (a : G) : a * a⁻¹ = 1 := mul_inv_cancel a

end

section
variable {α : Sort*} (p : α → Prop)

theorem exists_of_here (a : α) (h : p a) : ∃ x, p x := ⟨a, h⟩

end

/-- info: ReadingVariables.mul_inv_here.{u_1} {G : Type u_1} [Group G] (a : G) : a * a⁻¹ = 1 -/
#guard_msgs in
#check mul_inv_here

/--
info: ReadingVariables.exists_of_here.{u_1} {α : Sort u_1} (p : α → Prop) (a : α) (h : p a) :
  ∃ x, p x
-/
#guard_msgs (whitespace := lax) in
#check exists_of_here

end ReadingVariables
