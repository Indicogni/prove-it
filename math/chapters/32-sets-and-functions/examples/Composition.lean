-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# Composition
Lesson 32-03: what survives composition, and what a right inverse gives. Composing two surjective
maps: is the result surjective? A map with a right inverse: is it surjective?
-/
namespace Composition

/-- If `f` and `g` hit every point, so does `g ∘ f`, which applies `f` first. -/
theorem surj_comp {α β γ : Type*} (f : α → β) (g : β → γ) (hf : Function.Surjective f)
    (hg : Function.Surjective g) : Function.Surjective (g ∘ f) := by
  intro c -- @safe
  obtain ⟨b, rfl⟩ := hg c -- @at k1
  obtain ⟨a, rfl⟩ := hf b -- @at k2
  exact ⟨a, rfl⟩

/-- A map with a right inverse hits every point: `g b` is a point that `f` sends to `b`. -/
theorem surjective_of_rightInverse {α β : Type*} (f : α → β) (g : β → α)
    (h : Function.RightInverse g f) : Function.Surjective f :=
  fun b => ⟨g b, h b⟩

end Composition
