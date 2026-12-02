-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorClash
Core exercise (math lens) for lesson 05-05. Two facts about a natural number `n` look harmless one
at a time: `n` divides 3, and 2 divides `n`. Together they are impossible, because chaining them
gives `2 ∣ 3`, which is false. You prove that with `Nat.dvd_trans` (lesson 03-04), then prove the
hypotheses of the witness for the corrected theorem, which drops the parity demand, lets the
multiple vary, and bounds the divisor with `Nat.le_of_dvd` (lesson 04-01).
-/
namespace DivisorClash

-- >>> GAP g1 (core): prove False from hn and h2.
theorem dvd_three_clash (n : Nat) (hn : n ∣ 3) (h2 : 2 ∣ n) : False := by
  exact absurd (Nat.dvd_trans h2 hn) (by decide)
-- <<< GAP g1

/-- The corrected theorem: the clash came from two demands on `n` that no number meets. Drop the
parity demand and let the multiple vary: every divisor `n` of a positive number `m` is at most
`m`. Worked for you. -/
theorem divisor_le (n m : Nat) (hm : 0 < m) (hn : n ∣ m) : n ≤ m := by
  exact Nat.le_of_dvd hm hn

/-- Witness for `divisor_le`: the theorem applied at `n := 4`, `m := 12`. The `apply` line is
supplied, so the witness is tied to the theorem; Lean puts the values into each hypothesis, and
you prove each one at those values. -/
theorem divisor_le_witness : 4 ≤ 12 := by
  apply divisor_le 4 12
  · -- hm, at these values: 0 < 12
    -- >>> GAP g2 (core): prove hm at the values.
    decide
    -- <<< GAP g2
  · -- hn, at these values: 4 ∣ 12
    -- >>> GAP g3 (core): prove hn at the values.
    decide
    -- <<< GAP g3

end DivisorClash
