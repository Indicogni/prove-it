-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Selftest demo: a conjunction pattern used on a disjunction. -/
namespace AndPatternOnOr

theorem or_swap (p q : Prop) (h : p ∨ q) : q ∨ p := by
  obtain ⟨hp, hq⟩ := h
  exact Or.inl hq

end AndPatternOnOr
