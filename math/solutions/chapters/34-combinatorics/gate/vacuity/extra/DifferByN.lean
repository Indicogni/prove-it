-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Two different elements of s differ by exactly n": true for 1 and 5 mod 4, and too strong in
-- general. At s = {0, 2} and n = 1 the remainders agree and no two elements differ by 1, so the
-- pigeonhole law `holds_family` tells it apart.
∃ x ∈ s, ∃ y ∈ s, x ≠ y ∧ y - x = n
theorem refute_holds_family : ¬ ∀ (s : Finset ℤ) (n : ℕ), 0 < n → n < s.card →
    CountingGate.SharesResidue s n := by
  intro h
  have h0 := h {0, 2} 1 (by decide) (by decide)
  unfold CountingGate.SharesResidue at h0
  revert h0
  decide
