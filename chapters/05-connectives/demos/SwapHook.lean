-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# SwapHook
The chapter 05 hook: swapping the sides of a conjunction takes three lines; swapping the sides of
a disjunction needs two cases. Read-only, because the second proof uses `cases`, which 05-02
introduces. Shown in the chapter README and in `:::preview` folds only.
-/
namespace SwapHook

theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  intro h
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩

theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  intro h
  cases h with
  | inl hp => exact Or.inr hp
  | inr hq => exact Or.inl hq

end SwapHook
