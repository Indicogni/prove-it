-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumSplit
Read-the-state item 04-03-st. A teammate tried to prove `3 ∣ 1 + 2` by splitting the sum with
`Nat.dvd_add` (`demos/SumSplitThree.lean`) and got stuck. Here you prove the same statement
another way, and then a statement where splitting the sum is the right first move.
-/
namespace SumSplit

/-- The teammate's statement: 3 divides 1 + 2. -/
theorem three_dvd_sum : 3 ∣ 1 + 2 := by
  -- >>> GAP g1 (read-state): prove the goal without splitting the sum.
  exact Nat.dvd_refl 3
  -- <<< GAP g1

/-- Every natural number divides its own double, written as a sum. The line `apply Nat.dvd_add`
is supplied; each goal it leaves is yours. -/
theorem dvd_double (a : Nat) : a ∣ a + a := by
  apply Nat.dvd_add
  · -- the goal tagged h₁
    -- >>> GAP g2 (read-state): close this goal.
    exact Nat.dvd_refl a
    -- <<< GAP g2
  · -- the goal tagged h₂
    -- >>> GAP g3 (read-state): close this goal.
    exact Nat.dvd_refl a
    -- <<< GAP g3

end SumSplit
