-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MatchTheLemma
Core 04-01-ex2m (math variant). Divisibility on `Nat`: `a ∣ b` is read "a divides b". Two library
facts from lesson 03-04 are available, `Nat.dvd_refl` and `Nat.dvd_trans`. Read the objects and
hypotheses in each proof state, then match the goal with a library fact. Nothing here is about
`Int`.
-/
namespace MatchTheLemma

/-- Only an object, no hypotheses. -/
theorem dvd_self_of (a : Nat) : a ∣ a := by
  -- >>> GAP g1 (core): match the goal with a library fact.
  exact Nat.dvd_refl a
  -- <<< GAP g1

/-- Two links of a chain. -/
theorem dvd_link_of (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c := by
  -- >>> GAP g2 (core): join the two links into the goal.
  exact Nat.dvd_trans hab hbc
  -- <<< GAP g2

/-- Three links of a chain. -/
theorem dvd_link_three (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) : a ∣ d := by
  -- >>> GAP g3 (core): join the three links into the goal.
  exact Nat.dvd_trans (Nat.dvd_trans hab hbc) hcd
  -- <<< GAP g3

/-- Witness for `dvd_link_of`: the theorem itself at `a := 2`, `b := 4`, `c := 8`; one `decide`
per hypothesis, in order. -/
theorem dvd_link_of_witness : 2 ∣ 8 :=
  dvd_link_of 2 4 8 (by decide) (by decide)

/-- Witness for `dvd_link_three`: the theorem itself at `a := 2`, `b := 4`, `c := 8`, `d := 16`;
one `decide` per hypothesis, in order. -/
theorem dvd_link_three_witness : 2 ∣ 16 :=
  dvd_link_three 2 4 8 16 (by decide) (by decide) (by decide)

end MatchTheLemma
