-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CommonDivisorCore
Core 04-02-ex2m (math variant). A common divisor `d` of two positive numbers `a` and `b` is
positive, at most `a` and at most `b`. So two positive numbers have only finitely many common
divisors, and a greatest one exists. Both splits and every bullet are supplied. How many goals does
each bullet hold, and which library fact closes each one? The statement is about `Nat` only.
-/
namespace CommonDivisorCore

/-- `0 < d ∧ d ≤ a ∧ d ≤ b` is read `0 < d ∧ (d ≤ a ∧ d ≤ b)`. -/
theorem common_divisor_bounds (d a b : Nat) (ha : 0 < a) (hb : 0 < b) (hda : d ∣ a)
    (hdb : d ∣ b) : 0 < d ∧ d ≤ a ∧ d ≤ b := by
  constructor
  · -- the first bullet
    -- >>> GAP g1 (core): prove the goal of this bullet with a library fact.
    exact Nat.pos_of_dvd_of_pos hda ha
    -- <<< GAP g1
  · -- the second bullet: a goal of two parts
    constructor
    · -- its first part
      -- >>> GAP g2 (core): close this goal.
      exact Nat.le_of_dvd ha hda
      -- <<< GAP g2
    · -- its second part
      -- >>> GAP g3 (core): close this goal.
      exact Nat.le_of_dvd hb hdb
      -- <<< GAP g3

/-- Witness: `common_divisor_bounds` itself at `d := 3`, `a := 12`, `b := 18`; `decide` proves each
hypothesis at those values. -/
theorem common_divisor_bounds_witness : 0 < 3 ∧ 3 ≤ 12 ∧ 3 ≤ 18 :=
  common_divisor_bounds 3 12 18 (by decide) (by decide) (by decide) (by decide)

end CommonDivisorCore
