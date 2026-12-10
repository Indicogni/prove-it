-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CheckDigits
Mastery drill D1, software variant. A card number ends in a check digit, chosen so that a weighted
sum of all its digits is a multiple of 10 (the Luhn rule). The README says the rule in words.
Write the weighted sum, state what a check-digit function must do, and prove what the rule catches:
every change of one digit, and every swap of two neighbouring digits except one pair.
Digits are listed from the right: the head of the list is the check digit.
-/
namespace CheckDigits

/-- A digit in a doubled position: twice the digit, minus 9 when twice the digit passes 9. -/
def double9 (d : Nat) : Nat := if 9 < 2 * d then 2 * d - 9 else 2 * d

/-- The Luhn sum of a list of digits, listed from the right, as the README describes it. -/
-- >>> GAP s1 (gate): the weighted sum, from the README's prose.
def luhnSum (ds : List Nat) : Nat :=
  sorry -- GAP
-- <<< GAP s1

/-- A number passes the check when its Luhn sum is a multiple of 10. -/
def valid (ds : List Nat) : Bool := luhnSum ds % 10 == 0

/-- The check digit the issuer puts in front of `body` (the digits without their check digit). -/
def checkDigit (body : List Nat) : Nat := (10 - luhnSum (0 :: body) % 10) % 10

/-- What any check-digit function `f` must do, for every body of digits. -/
-- >>> GAP s2 (statement): what a check-digit function must do, for every body.
def spec (f : List Nat → Nat) : Prop :=
  sorry -- GAP
-- <<< GAP s2

-- >>> GAP helpers (gate): your own definitions and lemmas; you may leave this region empty.
-- <<< GAP helpers

/-- The supplied check digit does what `spec` asks. -/
theorem spec_checkDigit : spec checkDigit := by
  -- >>> GAP g1 (gate): prove it for every body.
  sorry -- GAP
  -- <<< GAP g1

/-- Changing one digit of a valid number, to any other digit, makes it fail the check. -/
theorem single_error (pre post : List Nat) (a b : Nat) (ha : a < 10) (hb : b < 10) (hab : a ≠ b)
    (h : valid (pre ++ a :: post) = true) : valid (pre ++ b :: post) = false := by
  -- >>> GAP g2 (gate): prove it, wherever the changed digit sits.
  sorry -- GAP
  -- <<< GAP g2

/-- Swapping two different neighbouring digits of a valid number makes it fail the check, unless
the two digits are 0 and 9. -/
theorem swap_detected (pre post : List Nat) (a b : Nat) (ha : a < 10) (hb : b < 10) (hab : a ≠ b)
    (h09 : ¬ (a = 0 ∧ b = 9)) (h90 : ¬ (a = 9 ∧ b = 0))
    (h : valid (pre ++ a :: b :: post) = true) : valid (pre ++ b :: a :: post) = false := by
  -- >>> GAP g3 (gate): prove it, wherever the pair sits.
  sorry -- GAP
  -- <<< GAP g3

/-- The exception is real: some valid number stays valid when a 0 and a 9 next to each other swap. -/
theorem swap_missed : ∃ pre post : List Nat,
    valid (pre ++ [0, 9] ++ post) = true ∧ valid (pre ++ [9, 0] ++ post) = true := by
  -- >>> GAP g4 (gate): name the digits around the pair, and let Lean check both sums.
  sorry -- GAP
  -- <<< GAP g4

end CheckDigits
