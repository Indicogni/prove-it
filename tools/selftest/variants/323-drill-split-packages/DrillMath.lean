-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DrillMath
Selftest drill variant `math`.
-/
namespace DrillMath

-- >>> GAP g1 (core): prove it
theorem drillmath (p q : Prop) (h : p ∧ q) : q ∧ p := by
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩
-- <<< GAP g1

/-- The hypotheses can be satisfied. -/
theorem drillmath_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩

end DrillMath
