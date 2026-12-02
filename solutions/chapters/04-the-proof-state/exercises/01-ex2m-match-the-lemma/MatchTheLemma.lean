-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MatchTheLemma
Core 04-01-ex2m (math variant). Divisibility on `Nat`: `m ∣ n` is read "m divides n". Three
library facts are available: `Nat.dvd_refl` and `Nat.dvd_trans` from lesson 03-04, and
`Nat.le_of_dvd` from this lesson. Read the objects and hypotheses in each proof state, then match
the goal with a library fact. Nothing here is about `Int`.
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

/-- A divisor of a divisor of a positive number is at most that number. -/
theorem le_of_dvd_of_dvd (m b c : Nat) (hc : 0 < c) (hmb : m ∣ b) (hbc : b ∣ c) : m ≤ c := by
  -- >>> GAP g3 (core): match the goal with a library fact, and build what it takes.
  exact Nat.le_of_dvd hc (Nat.dvd_trans hmb hbc)
  -- <<< GAP g3

/-- Witness for `dvd_link_of`: the theorem itself at `a := 2`, `b := 4`, `c := 8`; one `decide`
per hypothesis, in order. -/
theorem dvd_link_of_witness : 2 ∣ 8 :=
  dvd_link_of 2 4 8 (by decide) (by decide)

/-- Witness for `le_of_dvd_of_dvd`: the theorem itself at `m := 3`, `b := 6`, `c := 12`; one
`decide` per hypothesis, in order. -/
theorem le_of_dvd_of_dvd_witness : 3 ≤ 12 :=
  le_of_dvd_of_dvd 3 6 12 (by decide) (by decide) (by decide)

end MatchTheLemma
