-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorOfSumCore
Core 04-03-ex2m (math variant). Two facts about divisibility on `Nat`, each stated as an
implication: two numbers that divide each other are equal, and a common divisor divides a sum. The
library facts are `Nat.dvd_antisymm` and `Nat.dvd_add` (both lesson 04-03). Nothing here is about
`Int`.
-/
namespace DivisorOfSumCore

/-- If a divides b and b divides a, then a = b. The two `intro` lines are supplied. -/
theorem eq_of_mutual (a b : Nat) : a ∣ b → b ∣ a → a = b := by
  intro hab
  intro hba
  -- >>> GAP g1 (core): work backward from a = b with the library fact that ends in it.
  apply Nat.dvd_antisymm
  · exact hab
  · exact hba
  -- <<< GAP g1

/-- If a divides b and a divides c, then a divides b + c. The two `intro` lines are supplied. -/
theorem dvd_sum_of (a b c : Nat) : a ∣ b → a ∣ c → a ∣ b + c := by
  intro hab
  intro hac
  -- >>> GAP g2 (core): work backward from a ∣ b + c, then close each goal in its own bullet.
  apply Nat.dvd_add
  · exact hab
  · exact hac
  -- <<< GAP g2

/-- Witness for `eq_of_mutual`: the theorem itself at `a := 6`, `b := 6`; `decide` proves each
condition at those values. Two numbers that divide each other are equal, so no other values fit. -/
theorem eq_of_mutual_witness : 6 = 6 :=
  eq_of_mutual 6 6 (by decide) (by decide)

/-- Witness for `dvd_sum_of`: the theorem itself at `a := 3`, `b := 6`, `c := 9`; `decide`
proves each condition at those values. -/
theorem dvd_sum_of_witness : 3 ∣ 6 + 9 :=
  dvd_sum_of 3 6 9 (by decide) (by decide)

end DivisorOfSumCore
