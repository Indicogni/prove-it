-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CiteTheFact
Warm-up 03-04-ex1. Divisibility on `Nat` with the two library facts of lesson 03-04:
`Nat.dvd_refl` (every number divides itself) and `Nat.dvd_trans` (the divisibility chain).
The first proof is worked; the next two are yours. Nothing here is about `Int`.
-/
namespace CiteTheFact

/-- Worked: ten divides ten, by the library fact that every number divides itself. -/
theorem ten_dvd_ten : 10 ∣ 10 := Nat.dvd_refl 10

/-- Every natural number divides itself. -/
theorem dvd_self_any (a : Nat) : a ∣ a := by
  -- >>> GAP g1 (warm-up): cite the library fact that a number divides itself.
  exact Nat.dvd_refl a
  -- <<< GAP g1

/-- If `a` divides `b` and `b` divides `c`, then `a` divides `c`. -/
theorem dvd_link (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c := by
  -- >>> GAP g2 (warm-up): chain the two links with the library fact.
  exact Nat.dvd_trans hab hbc
  -- <<< GAP g2

/-- Witness for `dvd_link`: the theorem itself at `a := 2`, `b := 4`, `c := 8`. `decide` proves
each link at those numbers, so both hypotheses can hold at once. -/
theorem dvd_link_witness : 2 ∣ 8 :=
  dvd_link 2 4 8 (by decide) (by decide)

end CiteTheFact
