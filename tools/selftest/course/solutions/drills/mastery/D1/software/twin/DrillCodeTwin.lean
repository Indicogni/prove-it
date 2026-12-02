-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DrillCodeTwin
Selftest drill variant `software/twin`.
-/
namespace DrillCodeTwin

-- >>> GAP g1 (core): prove it
theorem drillcodetwin (p q : Prop) (h : p ∧ q) : q ∧ p := by
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩
-- <<< GAP g1

/-- The hypotheses can be satisfied. -/
theorem drillcodetwin_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩

end DrillCodeTwin
