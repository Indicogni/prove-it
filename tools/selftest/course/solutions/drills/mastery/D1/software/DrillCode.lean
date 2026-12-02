-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DrillCode
Selftest drill variant `software`.
-/
namespace DrillCode

-- >>> GAP g1 (core): prove it
theorem drillcode (p q : Prop) (h : p ∧ q) : q ∧ p := by
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩
-- <<< GAP g1

/-- The hypotheses can be satisfied. -/
theorem drillcode_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩

end DrillCode
