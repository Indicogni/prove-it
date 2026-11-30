-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CommonDivisorCore
Core 04-02-ex2m (math variant). A number that divides each of `a`, `b` and `c` is a common divisor
of all three. Here the candidate is `a` itself; you know that `a` divides `b` and that `b` divides
`c`. Both splits and every bullet are supplied. How many goals does each bullet hold,
and which library fact closes each one? The statement is about `Nat` only.
-/
namespace CommonDivisorCore

/-- `a ∣ a ∧ a ∣ b ∧ a ∣ c` is read `a ∣ a ∧ (a ∣ b ∧ a ∣ c)`. -/
theorem common_divisor_three (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) :
    a ∣ a ∧ a ∣ b ∧ a ∣ c := by
  constructor
  · -- the first bullet
    -- >>> GAP g1 (core): prove the goal of this bullet with a library fact.
    exact Nat.dvd_refl a
    -- <<< GAP g1
  · -- the second bullet: a goal of two parts
    constructor
    · -- its first part
      -- >>> GAP g2 (core): close this goal.
      exact hab
      -- <<< GAP g2
    · -- its second part
      -- >>> GAP g3 (core): close this goal.
      exact Nat.dvd_trans hab hbc
      -- <<< GAP g3

/-- Witness: `common_divisor_three` itself at `a := 2`, `b := 4`, `c := 8`; `decide` proves each
hypothesis (`2 ∣ 4`, then `4 ∣ 8`) at those values. -/
theorem common_divisor_three_witness : 2 ∣ 2 ∧ 2 ∣ 4 ∧ 2 ∣ 8 :=
  common_divisor_three 2 4 8 (by decide) (by decide)

end CommonDivisorCore
