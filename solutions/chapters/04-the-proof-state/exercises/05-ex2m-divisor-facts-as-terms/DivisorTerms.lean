-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorTerms
Core 04-05-ex2m (math variant): facts about divisibility on `Nat`, proved by terms with no `by`.
The library facts are `Nat.dvd_trans`, `Nat.le_of_dvd`, `Nat.dvd_add` and `Nat.dvd_antisymm`. A
bound on a common divisor of three numbers in one nested term, a pair of two bounds, and an
equation built with `have` and `show … from`.
-/
namespace DivisorTerms

/-- A common divisor of `a`, `b` and `c` is at most `a + b + c`, when that sum is positive. -/
theorem le_sum_three (d a b c : Nat) (hpos : 0 < a + b + c) (hda : d ∣ a) (hdb : d ∣ b)
    (hdc : d ∣ c) : d ≤ a + b + c :=
  -- >>> GAP g1 (core): one nested term, with no by.
  Nat.le_of_dvd hpos (Nat.dvd_add (Nat.dvd_add hda hdb) hdc)
  -- <<< GAP g1

/-- Two positive numbers that divide each other: each is at most the other. -/
theorem le_both_ways (a b : Nat) (ha : 0 < a) (hb : 0 < b) (hab : a ∣ b) (hba : b ∣ a) :
    a ≤ b ∧ b ≤ a :=
  -- >>> GAP g2 (core): one pair, with no by.
  ⟨Nat.le_of_dvd hb hab, Nat.le_of_dvd ha hba⟩
  -- <<< GAP g2

/-- Three numbers that divide each other in a cycle: the first equals the last. The term names
`a ∣ c` with `have`; its proof is yours. Then `show` restates the goal, and the last step is
supplied. -/
theorem cycle_ends (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hca : c ∣ a) : a = c :=
  have hac : a ∣ c :=
    -- >>> GAP g3 (core): a term of type a ∣ c.
    Nat.dvd_trans hab hbc
    -- <<< GAP g3
  show a = c from Nat.dvd_antisymm hac hca

/-- Witness: `le_sum_three` at `d := 3`, `a := 6`, `b := 9`, `c := 12`; `decide` proves each
hypothesis. -/
theorem le_sum_three_witness : 3 ≤ 6 + 9 + 12 :=
  le_sum_three 3 6 9 12 (by decide) (by decide) (by decide) (by decide)

/-- Witness: `le_both_ways` at `a := 7`, `b := 7`. -/
theorem le_both_ways_witness : 7 ≤ 7 ∧ 7 ≤ 7 :=
  le_both_ways 7 7 (by decide) (by decide) (by decide) (by decide)

/-- Witness: `cycle_ends` at `a := 4`, `b := 4`, `c := 4`. -/
theorem cycle_ends_witness : 4 = 4 :=
  cycle_ends 4 4 4 (by decide) (by decide) (by decide)

end DivisorTerms
