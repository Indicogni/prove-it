-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorClash
Core exercise (math lens) for lesson 05-05. Two facts about a natural number `n` look harmless one
at a time: `n` divides 3, and 2 divides `n`. Together they are impossible, because chaining them
gives `2 ∣ 3`, which is false. You prove that, then prove the hypotheses of the witness for the
corrected theorem, where the multiple `m` is a variable instead of 3. The only library fact you
need is `Nat.dvd_trans` (04-04).
-/
namespace DivisorClash

-- >>> GAP g1 (core): prove False from hn and h2.
theorem dvd_three_clash (n : Nat) (hn : n ∣ 3) (h2 : 2 ∣ n) : False := by
  exact absurd (Nat.dvd_trans h2 hn) (by decide)
-- <<< GAP g1

/-- The corrected theorem: the clash came from pinning the multiple at 3. Let it vary: if `n`
divides `m` and 2 divides `n`, then 2 divides `m`. Worked for you. -/
theorem two_dvd_of_dvd (n m : Nat) (hn : n ∣ m) (h2 : 2 ∣ n) : 2 ∣ m := by
  exact Nat.dvd_trans h2 hn

/-- Witness for `two_dvd_of_dvd`: the theorem applied at `n := 4`, `m := 12`. The `apply` line
is supplied, so the witness is tied to the theorem; Lean puts the values into each hypothesis, and
you prove each one at those values. -/
theorem two_dvd_of_dvd_witness : 2 ∣ 12 := by
  apply two_dvd_of_dvd 4 12
  · -- hn, at these values: 4 ∣ 12
    -- >>> GAP g2 (core): prove hn at the values.
    decide
    -- <<< GAP g2
  · -- h2, at these values: 2 ∣ 4
    -- >>> GAP g3 (core): prove h2 at the values.
    decide
    -- <<< GAP g3

end DivisorClash
