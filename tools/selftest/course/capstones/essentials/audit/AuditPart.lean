-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AuditPart
Selftest capstone audit part.
-/
namespace AuditPart

-- >>> GAP g1 (core): prove it
theorem audit_part (p q : Prop) (h : p ∧ q) : q := by
  sorry -- GAP
-- <<< GAP g1

/-- The hypotheses can be satisfied. -/
theorem audit_part_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩

end AuditPart
