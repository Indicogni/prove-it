-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FactUsedTwice
Core 04-04-ex2m (math variant). Divisibility on `Nat`. In `dvd_both` one fact, `a ∣ c`, is needed
in both halves of the goal; you prove it once, under a name. In `dvd_far` the last step comes
first: the `suffices` line says what is enough, and you prove both parts. The only library fact
is `Nat.dvd_trans`. Nothing here is about `Int`.
-/
namespace FactUsedTwice

/-- From a chain of three links, a divides both c and d. -/
theorem dvd_both (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) :
    a ∣ c ∧ a ∣ d := by
  have hac : a ∣ c :=
    -- >>> GAP g1 (core): a proof that a divides c, from two of the links.
    Nat.dvd_trans hab hbc
    -- <<< GAP g1
  -- >>> GAP g2 (core): split the pair, and use hac in both halves.
  constructor
  · exact hac
  · exact Nat.dvd_trans hac hcd
  -- <<< GAP g2

/-- Four links, with the last step stated first. -/
theorem dvd_far (a b c d e : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) (hde : d ∣ e) :
    a ∣ e := by
  suffices had : a ∣ d by
    -- >>> GAP g3 (core): prove a ∣ e, using had and the last link.
    exact Nat.dvd_trans had hde
    -- <<< GAP g3
  -- >>> GAP g4 (core): write the checkpoint show a ∣ d, then prove it.
  show a ∣ d
  have hac : a ∣ c := Nat.dvd_trans hab hbc
  exact Nat.dvd_trans hac hcd
  -- <<< GAP g4

/-- Witness for `dvd_both`: the theorem itself at `2, 4, 8, 16`; one `decide` per hypothesis. -/
theorem dvd_both_witness : 2 ∣ 8 ∧ 2 ∣ 16 :=
  dvd_both 2 4 8 16 (by decide) (by decide) (by decide)

/-- Witness for `dvd_far`: the theorem itself at `2, 4, 8, 16, 32`; one `decide` per hypothesis. -/
theorem dvd_far_witness : 2 ∣ 32 :=
  dvd_far 2 4 8 16 32 (by decide) (by decide) (by decide) (by decide)

end FactUsedTwice
