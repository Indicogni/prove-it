-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumsPart
Selftest capstone option (b).
-/
namespace SumsPart

-- >>> GAP g1 (core): prove it
theorem sums_part (p q : Prop) (h : p ∧ q) : p := by
  sorry -- GAP
-- <<< GAP g1

/-- The hypotheses can be satisfied. -/
theorem sums_part_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩

end SumsPart
