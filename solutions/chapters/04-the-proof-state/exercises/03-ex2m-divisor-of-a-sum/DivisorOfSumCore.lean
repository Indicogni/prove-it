-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorOfSumCore
Core 04-03-ex2m (math variant). Two facts about divisibility on `Nat`, each stated as an
implication: a chain of two divisors, and a divisor of a sum. The library facts are
`Nat.dvd_trans` (lesson 03-04) and `Nat.dvd_add` (lesson 04-03). Nothing here is about `Int`.
-/
namespace DivisorOfSumCore

/-- If a divides b and b divides c, then a divides c. The two `intro` lines are supplied. -/
theorem dvd_of_links (a b c : Nat) : a ∣ b → b ∣ c → a ∣ c := by
  intro hab
  intro hbc
  -- >>> GAP g1 (core): work backward from a ∣ c with Nat.dvd_trans, then close what is left.
  apply Nat.dvd_trans hab
  assumption
  -- <<< GAP g1

/-- If a divides b and a divides c, then a divides b + c. The two `intro` lines and the line
`apply Nat.dvd_add` are supplied; each goal it leaves is yours. -/
theorem dvd_sum_of (a b c : Nat) : a ∣ b → a ∣ c → a ∣ b + c := by
  intro hab
  intro hac
  apply Nat.dvd_add
  · -- the goal tagged h₁
    -- >>> GAP g2 (core): close this goal.
    exact hab
    -- <<< GAP g2
  · -- the goal tagged h₂
    -- >>> GAP g3 (core): close this goal.
    exact hac
    -- <<< GAP g3

/-- Witness for `dvd_of_links`: the theorem itself at `a := 2`, `b := 4`, `c := 8`; `decide`
proves each condition at those values. -/
theorem dvd_of_links_witness : 2 ∣ 8 :=
  dvd_of_links 2 4 8 (by decide) (by decide)

/-- Witness for `dvd_sum_of`: the theorem itself at `a := 3`, `b := 6`, `c := 9`; `decide`
proves each condition at those values. -/
theorem dvd_sum_of_witness : 3 ∣ 6 + 9 :=
  dvd_sum_of 3 6 9 (by decide) (by decide)

end DivisorOfSumCore
