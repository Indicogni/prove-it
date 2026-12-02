-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# ChoiceItself
Lesson 32-04: the axiom of choice as Lean states it. What does `Classical.choice` take, and what
does it give back? And which axiom does `Classical.choose` rest on?
-/
namespace ChoiceItself

/-- info: Classical.choice.{u} {α : Sort u} : Nonempty α → α -/
#guard_msgs in
#check Classical.choice

/--
info: inductive Nonempty.{u} : Sort u → Prop
number of parameters: 1
constructors:
Nonempty.intro : ∀ {α : Sort u} (val : α), Nonempty α
-/
#guard_msgs in
#print Nonempty

/-- info: 'Classical.choose' depends on axioms: [Classical.choice] -/
#guard_msgs in
#print axioms Classical.choose

end ChoiceItself
