-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GuessTheName
Warm-up for lesson 11-03. Three facts the library already proves. For each one, guess the
library name from the statement, check the guess with `#check` on a scratch line, then close the
goal with `exact` and the name. Which part of each statement does the name spell out?
-/
namespace GuessTheName

/-- The length of two lists joined is the sum of their lengths. -/
theorem length_append_eq (xs ys : List Nat) : (xs ++ ys).length = xs.length + ys.length := by
  -- >>> GAP g1 (warm-up): the library fact about the length of an append.
  exact List.length_append
  -- <<< GAP g1

/-- Reversing a list does not change its length. -/
theorem length_reverse_eq (xs : List Nat) : xs.reverse.length = xs.length := by
  -- >>> GAP g2 (warm-up): the library fact about the length of a reverse.
  exact List.length_reverse
  -- <<< GAP g2

/-- A number that divides two numbers divides their sum. -/
theorem dvd_add_of_dvd_of_dvd (a b c : Nat) (hb : a ∣ b) (hc : a ∣ c) : a ∣ b + c := by
  -- >>> GAP g3 (warm-up): the library fact "divides a sum", applied to hb and hc.
  exact Nat.dvd_add hb hc
  -- <<< GAP g3

/-- Witness: `dvd_add_of_dvd_of_dvd` at `a := 3`, `b := 6`, `c := 9`; one `decide` per
hypothesis, in order. -/
theorem dvd_add_of_dvd_of_dvd_witness : 3 ∣ 6 + 9 :=
  dvd_add_of_dvd_of_dvd 3 6 9 (by decide) (by decide)

end GuessTheName
