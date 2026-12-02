-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# RightInverse
Lesson 32-04, the right inverse. `f` is surjective: every `b` has some `a` with `f a = b`. Is there
one function `g` that returns such an `a` for every `b` at once? Watch what the `choose` tactic does
to the context. Nothing in this file says how to compute `g`.
-/
namespace RightInverse

/-- Every surjection has a right inverse: a function `g` with `f (g b) = b` for every `b`. -/
theorem exists_right_inverse {α β : Type} (f : α → β) (hf : Function.Surjective f) :
    ∃ g : β → α, ∀ b, f (g b) = b := by
  choose g hg using hf -- @at s1 -- @safe
  exact ⟨g, hg⟩ -- @at s2 -- @safe

/-- The same statement, proved by a term: for each `b`, the point `Classical.choose` picks from
the proof `hf b`, and `Classical.choose_spec` for the equation it satisfies. -/
theorem exists_right_inverse_term {α β : Type} (f : α → β) (hf : Function.Surjective f) :
    ∃ g : β → α, ∀ b, f (g b) = b :=
  ⟨fun b => Classical.choose (hf b), fun b => Classical.choose_spec (hf b)⟩

end RightInverse
