-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# Cantor
Core exercise for lesson 32-03: Cantor's theorem, for sets. No function from a type `α` to the
sets of elements of `α` hits every set, for every type at once, finite or not. That is the half of
"`α` is smaller than its power set" that says no map is onto; the file says nothing about the real
numbers.
-/
namespace Cantor

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- Cantor's theorem: for every `f : α → Set α`, some set of `α` is not `f a` for any `a`. -/
theorem cantor {α : Type*} (f : α → Set α) : ¬ Function.Surjective f := by
  -- >>> GAP g1 (core): name a set that f misses, and show that f misses it.
  intro hf
  obtain ⟨a, ha⟩ := hf {x | x ∉ f x}
  have h1 : a ∉ f a := by
    intro h
    have h' := h
    rw [ha] at h'
    exact h' h
  apply h1
  rw [ha]
  exact h1
  -- <<< GAP g1

end Cantor
