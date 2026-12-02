-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortPart
Selftest capstone option (a).
-/
namespace SortPart

-- >>> GAP g1 (core): prove it
theorem sort_part (p q : Prop) (h : p ∧ q) : q ∧ p := by
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩
-- <<< GAP g1

/-- The hypotheses can be satisfied. -/
theorem sort_part_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩

end SortPart
