-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# RightInverseInjective
Core item for lesson 32-04. A surjection has a right inverse; prove that the right inverse is
also injective. The statement says that such a `g` exists. It does not say how to compute one.
-/
namespace RightInverseInjective

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- Every surjection `f` has a right inverse `g`, and that `g` sends different points to
different points. -/
theorem right_inverse_injective {α β : Type} (f : α → β) (hf : Function.Surjective f) :
    ∃ g : β → α, (∀ b, f (g b) = b) ∧ Function.Injective g := by
  -- >>> GAP g1 (core): build g from hf, then show that g b₁ = g b₂ forces b₁ = b₂.
  choose g hg using hf
  refine ⟨g, hg, ?_⟩
  intro b₁ b₂ h
  rw [← hg b₁, ← hg b₂, h]
  -- <<< GAP g1

/-- Witness: halving on the natural numbers is surjective (`2 * b` halves to `b`), so it has an
injective right inverse. -/
theorem right_inverse_injective_witness :
    ∃ g : ℕ → ℕ, (∀ b, g b / 2 = b) ∧ Function.Injective g :=
  right_inverse_injective (fun n : ℕ => n / 2) (fun b => ⟨2 * b, by show 2 * b / 2 = b; omega⟩)

end RightInverseInjective
