-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FactUsedTwice
Core 04-04-ex2m (math variant), on `Nat`. In `dvd_and_le` one fact, `a ∣ c`, is needed in both
halves of the goal; you prove it once, under a name. In `cycle_eq` the last step comes first: the
`suffices` line says what is enough, and you prove both parts. The library facts are
`Nat.dvd_trans`, `Nat.le_of_dvd` and `Nat.dvd_antisymm`. Nothing here is about `Int`.
-/
namespace FactUsedTwice

/-- A divisor of a divisor of a positive number `c` divides `c` and is at most `c`. -/
theorem dvd_and_le (a b c : Nat) (hc : 0 < c) (hab : a ∣ b) (hbc : b ∣ c) :
    a ∣ c ∧ a ≤ c := by
  have hac : a ∣ c :=
    -- >>> GAP g1 (core): a proof that a divides c, from two of the hypotheses.
    Nat.dvd_trans hab hbc
    -- <<< GAP g1
  -- >>> GAP g2 (core): split the pair, and use hac in both halves.
  constructor
  · exact hac
  · exact Nat.le_of_dvd hc hac
  -- <<< GAP g2

/-- Three numbers that divide each other in a cycle: the first two are equal. -/
theorem cycle_eq (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hca : c ∣ a) : a = b := by
  suffices hba : b ∣ a by
    -- >>> GAP g3 (core): prove a = b, using hba and one more hypothesis.
    exact Nat.dvd_antisymm hab hba
    -- <<< GAP g3
  -- >>> GAP g4 (core): write the checkpoint show b ∣ a, then prove it.
  show b ∣ a
  exact Nat.dvd_trans hbc hca
  -- <<< GAP g4

/-- Witness for `dvd_and_le`: the theorem itself at `3, 6, 12`; one `decide` per hypothesis. -/
theorem dvd_and_le_witness : 3 ∣ 12 ∧ 3 ≤ 12 :=
  dvd_and_le 3 6 12 (by decide) (by decide) (by decide)

/-- Witness for `cycle_eq`: the theorem itself at `5, 5, 5`; one `decide` per hypothesis. Numbers
that divide each other in a cycle are all equal, so no other values fit. -/
theorem cycle_eq_witness : 5 = 5 :=
  cycle_eq 5 5 5 (by decide) (by decide) (by decide)

end FactUsedTwice
