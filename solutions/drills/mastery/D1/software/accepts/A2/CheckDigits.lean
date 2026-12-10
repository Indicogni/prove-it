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
-- the sum from position `i` of the list on (position 0 is the head, the rightmost digit)
def luhnAux (i : Nat) (ds : List Nat) : Nat :=
  match ds with
  | [] => 0
  | d :: rest => (if i % 2 == 1 then double9 d else d) + luhnAux (i + 1) rest

def luhnSum (ds : List Nat) : Nat := luhnAux 0 ds
-- <<< GAP s1

/-- A number passes the check when its Luhn sum is a multiple of 10. -/
def valid (ds : List Nat) : Bool := luhnSum ds % 10 == 0

/-- The check digit the issuer puts in front of `body` (the digits without their check digit). -/
def checkDigit (body : List Nat) : Nat := (10 - luhnSum (0 :: body) % 10) % 10

/-- What any check-digit function `f` must do, for every body of digits. -/
-- >>> GAP s2 (statement): what a check-digit function must do, for every body.
def spec (f : List Nat → Nat) : Prop :=
  ∀ body : List Nat, f body < 10 ∧ valid (f body :: body) = true
-- <<< GAP s2

-- >>> GAP helpers (gate): your own definitions and lemmas; you may leave this region empty.
/-- The weighted sum with a flag: `true` when the head of the list sits in a doubled position. -/
def luhnFrom (dbl : Bool) (ds : List Nat) : Nat :=
  match dbl, ds with
  | _, [] => 0
  | false, d :: rest => d + luhnFrom true rest
  | true, d :: rest => double9 d + luhnFrom false rest

/-- The flag after `n` digits: it changes at every digit. -/
def flipN (n : Nat) (dbl : Bool) : Bool :=
  match n with
  | 0 => dbl
  | n + 1 => flipN n (!dbl)

/-- The weight of one digit under a flag. -/
def weigh (dbl : Bool) (d : Nat) : Nat := if dbl then double9 d else d

theorem luhnAux_eq (ds : List Nat) : ∀ i, luhnAux i ds = luhnFrom (i % 2 == 1) ds := by
  induction ds with
  | nil => intro i; simp [luhnAux, luhnFrom]
  | cons d rest ih =>
    intro i
    rw [luhnAux, ih (i + 1)]
    by_cases h : i % 2 = 1
    · have h' : (i + 1) % 2 = 0 := by omega
      simp [h, h', luhnFrom]
    · have h0 : i % 2 = 0 := by omega
      have h' : (i + 1) % 2 = 1 := by omega
      simp [h0, h', luhnFrom]

theorem luhnSum_eq (ds : List Nat) : luhnSum ds = luhnFrom false ds := by
  simp [luhnSum, luhnAux_eq]

theorem luhnFrom_append (pre ds : List Nat) (dbl : Bool) :
    luhnFrom dbl (pre ++ ds) = luhnFrom dbl pre + luhnFrom (flipN pre.length dbl) ds := by
  induction pre generalizing dbl with
  | nil => simp [luhnFrom, flipN]
  | cons d pre ih => cases dbl <;> simp [luhnFrom, ih, flipN] <;> omega

theorem luhnFrom_cons (dbl : Bool) (d : Nat) (ds : List Nat) :
    luhnFrom dbl (d :: ds) = weigh dbl d + luhnFrom (!dbl) ds := by
  cases dbl <;> simp [luhnFrom, weigh]

theorem luhnSum_cons (c : Nat) (body : List Nat) : luhnSum (c :: body) = c + luhnSum (0 :: body) := by
  simp [luhnSum_eq, luhnFrom]

/-- Two different digits never weigh the same, modulo 10. -/
theorem weigh_inj (dbl : Bool) : ∀ a < 10, ∀ b < 10, weigh dbl a % 10 = weigh dbl b % 10 → a = b := by
  cases dbl <;> decide

/-- Swapping two neighbours keeps the sum modulo 10 only for equal digits, or for 0 and 9. -/
theorem weigh_swap (dbl : Bool) : ∀ a < 10, ∀ b < 10,
    (weigh dbl a + weigh (!dbl) b) % 10 = (weigh dbl b + weigh (!dbl) a) % 10 →
      a = b ∨ (a = 0 ∧ b = 9) ∨ (a = 9 ∧ b = 0) := by
  cases dbl <;> decide
-- <<< GAP helpers

/-- The supplied check digit does what `spec` asks. -/
theorem spec_checkDigit : spec checkDigit := by
  -- >>> GAP g1 (gate): prove it for every body.
  intro body
  unfold checkDigit valid
  constructor
  · omega
  · rw [luhnSum_cons]
    simp only [beq_iff_eq]
    omega
  -- <<< GAP g1

/-- Changing one digit of a valid number, to any other digit, makes it fail the check. -/
theorem single_error (pre post : List Nat) (a b : Nat) (ha : a < 10) (hb : b < 10) (hab : a ≠ b)
    (h : valid (pre ++ a :: post) = true) : valid (pre ++ b :: post) = false := by
  -- >>> GAP g2 (gate): prove it, wherever the changed digit sits.
  simp only [valid, luhnSum_eq, luhnFrom_append, luhnFrom_cons, beq_iff_eq] at h ⊢
  apply Bool.eq_false_iff.mpr
  intro h2
  simp only [beq_iff_eq] at h2
  exact hab (weigh_inj (flipN pre.length false) a ha b hb (by omega))
  -- <<< GAP g2

/-- Swapping two different neighbouring digits of a valid number makes it fail the check, unless
the two digits are 0 and 9. -/
theorem swap_detected (pre post : List Nat) (a b : Nat) (ha : a < 10) (hb : b < 10) (hab : a ≠ b)
    (h09 : ¬ (a = 0 ∧ b = 9)) (h90 : ¬ (a = 9 ∧ b = 0))
    (h : valid (pre ++ a :: b :: post) = true) : valid (pre ++ b :: a :: post) = false := by
  -- >>> GAP g3 (gate): prove it, wherever the pair sits.
  simp only [valid, luhnSum_eq, luhnFrom_append, luhnFrom_cons, Bool.not_not, beq_iff_eq] at h ⊢
  apply Bool.eq_false_iff.mpr
  intro h2
  simp only [beq_iff_eq] at h2
  rcases weigh_swap (flipN pre.length false) a ha b hb (by omega) with e | e | e
  · exact hab e
  · exact h09 e
  · exact h90 e
  -- <<< GAP g3

/-- The exception is real: some valid number stays valid when a 0 and a 9 next to each other swap. -/
theorem swap_missed : ∃ pre post : List Nat,
    valid (pre ++ [0, 9] ++ post) = true ∧ valid (pre ++ [9, 0] ++ post) = true := by
  -- >>> GAP g4 (gate): name the digits around the pair, and let Lean check both sums.
  exact ⟨[1], [], by decide, by decide⟩
  -- <<< GAP g4

end CheckDigits
