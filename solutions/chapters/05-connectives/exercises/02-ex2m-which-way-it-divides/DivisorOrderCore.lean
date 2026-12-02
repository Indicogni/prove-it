-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorOrderCore
Core 05-02-ex2m (math variant). Of two positive natural numbers `a` and `b`, one divides the
other. Then one is at most the other, in the same direction. The case split is supplied; in each
case one side of the goal follows by `Nat.le_of_dvd` and the other may be false, so each case is a
choice. Core `Nat` only.
-/
namespace DivisorOrderCore

theorem le_or_le_of_dvd (a b : Nat) (ha : 0 < a) (hb : 0 < b) (h : a ∣ b ∨ b ∣ a) :
    a ≤ b ∨ b ≤ a := by
  rcases h with hab | hba
  · -- the case a ∣ b
    -- >>> GAP g1 (core): a divides b, and b is positive: which side of the goal can you prove?
    left
    exact Nat.le_of_dvd hb hab
    -- <<< GAP g1
  · -- the case b ∣ a
    -- >>> GAP g2 (core): the other case, the other side.
    right
    exact Nat.le_of_dvd ha hba
    -- <<< GAP g2

/-- Witness: `le_or_le_of_dvd` at `a := 2`, `b := 6`; one `decide` per hypothesis, in order. -/
theorem le_or_le_of_dvd_witness : 2 ≤ 6 ∨ 6 ≤ 2 :=
  le_or_le_of_dvd 2 6 (by decide) (by decide) (by decide)

end DivisorOrderCore
