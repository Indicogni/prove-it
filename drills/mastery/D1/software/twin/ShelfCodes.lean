-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShelfCodes
Mastery drill D1, software variant, twin. A product barcode ends in a check digit, chosen so that
a weighted sum of all its digits is a multiple of 10 (the rule of EAN-13 and UPC-A barcodes). The
README says the rule in words. Write the weighted sum, state what a check-digit function must do,
and prove what the rule catches: every change of one digit, and every swap of two neighbouring
digits except some pairs. Digits are listed from the right: the head of the list is the check digit.
-/
namespace ShelfCodes

/-- The weight of a digit in a tripled position. -/
def triple (d : Nat) : Nat := 3 * d

/-- The barcode sum of a list of digits, listed from the right, as the README describes it. -/
-- >>> GAP s1 (gate): the weighted sum, from the README's prose.
def codeSum (ds : List Nat) : Nat :=
  sorry -- GAP
-- <<< GAP s1

/-- A barcode passes the check when its sum is a multiple of 10. -/
def valid (ds : List Nat) : Bool := codeSum ds % 10 == 0

/-- The check digit the printer puts in front of `body` (the digits without their check digit). -/
def checkDigit (body : List Nat) : Nat := (10 - codeSum (0 :: body) % 10) % 10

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

/-- Changing one digit of a valid barcode, to any other digit, makes it fail the check. -/
theorem single_error (pre post : List Nat) (a b : Nat) (ha : a < 10) (hb : b < 10) (hab : a ≠ b)
    (h : valid (pre ++ a :: post) = true) : valid (pre ++ b :: post) = false := by
  -- >>> GAP g2 (gate): prove it, wherever the changed digit sits.
  sorry -- GAP
  -- <<< GAP g2

/-- Swapping two neighbouring digits of a valid barcode makes it fail the check, unless the two
digits are equal or 5 apart. -/
theorem swap_detected (pre post : List Nat) (a b : Nat) (ha : a < 10) (hb : b < 10) (hab : a ≠ b)
    (h5 : a + 5 ≠ b) (h5' : b + 5 ≠ a)
    (h : valid (pre ++ a :: b :: post) = true) : valid (pre ++ b :: a :: post) = false := by
  -- >>> GAP g3 (gate): prove it, wherever the pair sits.
  sorry -- GAP
  -- <<< GAP g3

/-- The exception is real: some valid barcode stays valid when a 0 and a 5 next to each other swap. -/
theorem swap_missed : ∃ pre post : List Nat,
    valid (pre ++ [0, 5] ++ post) = true ∧ valid (pre ++ [5, 0] ++ post) = true := by
  -- >>> GAP g4 (gate): name the digits around the pair, and let Lean check both sums.
  sorry -- GAP
  -- <<< GAP g4

end ShelfCodes
