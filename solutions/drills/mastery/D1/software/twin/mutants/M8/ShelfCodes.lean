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
  match ds with
  | [] => 0
  | [a] => a
  | a :: b :: rest => a + triple b + codeSum rest
-- <<< GAP s1

/-- A barcode passes the check when its sum is a multiple of 10. -/
def valid (ds : List Nat) : Bool := codeSum ds % 10 == 0

/-- The check digit the printer puts in front of `body` (the digits without their check digit). -/
def checkDigit (body : List Nat) : Nat := if body = [] then 5 else (10 - codeSum (0 :: body) % 10) % 10

/-- What any check-digit function `f` must do, for every body of digits. -/
-- >>> GAP s2 (statement): what a check-digit function must do, for every body.
def spec (f : List Nat → Nat) : Prop :=
  ∀ body : List Nat, f body < 10 ∧ valid (f body :: body) = true
-- <<< GAP s2

-- >>> GAP helpers (gate): your own definitions and lemmas; you may leave this region empty.
/-- The weighted sum with a flag: `true` when the head of the list sits in a tripled position. -/
def sumFrom (tri : Bool) (ds : List Nat) : Nat :=
  match tri, ds with
  | _, [] => 0
  | false, d :: rest => d + sumFrom true rest
  | true, d :: rest => triple d + sumFrom false rest

/-- The flag after `n` digits: it changes at every digit. -/
def flipN (n : Nat) (tri : Bool) : Bool :=
  match n with
  | 0 => tri
  | n + 1 => flipN n (!tri)

/-- The weight of one digit under a flag. -/
def weigh (tri : Bool) (d : Nat) : Nat := if tri then triple d else d

theorem codeSum_eq (ds : List Nat) : codeSum ds = sumFrom false ds := by
  induction ds using codeSum.induct with
  | case1 => rfl
  | case2 a => simp [codeSum, sumFrom]
  | case3 a b rest ih => simp [codeSum, sumFrom, ih]; omega

theorem sumFrom_append (pre ds : List Nat) (tri : Bool) :
    sumFrom tri (pre ++ ds) = sumFrom tri pre + sumFrom (flipN pre.length tri) ds := by
  induction pre generalizing tri with
  | nil => simp [sumFrom, flipN]
  | cons d pre ih => cases tri <;> simp [sumFrom, ih, flipN] <;> omega

theorem sumFrom_cons (tri : Bool) (d : Nat) (ds : List Nat) :
    sumFrom tri (d :: ds) = weigh tri d + sumFrom (!tri) ds := by
  cases tri <;> simp [sumFrom, weigh]

theorem codeSum_cons (c : Nat) (body : List Nat) : codeSum (c :: body) = c + codeSum (0 :: body) := by
  cases body with
  | nil => simp [codeSum]
  | cons b rest => simp [codeSum]; omega

/-- Two different digits never weigh the same, modulo 10. -/
theorem weigh_inj (tri : Bool) : ∀ a < 10, ∀ b < 10, weigh tri a % 10 = weigh tri b % 10 → a = b := by
  cases tri <;> decide

/-- Swapping two neighbours keeps the sum modulo 10 only for equal digits, or digits 5 apart. -/
theorem weigh_swap (tri : Bool) : ∀ a < 10, ∀ b < 10,
    (weigh tri a + weigh (!tri) b) % 10 = (weigh tri b + weigh (!tri) a) % 10 →
      a = b ∨ a + 5 = b ∨ b + 5 = a := by
  cases tri <;> decide
-- <<< GAP helpers

/-- The supplied check digit does what `spec` asks. -/
theorem spec_checkDigit : spec checkDigit := by
  -- >>> GAP g1 (gate): prove it for every body.
  intro body
  unfold checkDigit valid
  constructor
  · omega
  · rw [codeSum_cons]
    simp only [beq_iff_eq]
    omega
  -- <<< GAP g1

/-- Changing one digit of a valid barcode, to any other digit, makes it fail the check. -/
theorem single_error (pre post : List Nat) (a b : Nat) (ha : a < 10) (hb : b < 10) (hab : a ≠ b)
    (h : valid (pre ++ a :: post) = true) : valid (pre ++ b :: post) = false := by
  -- >>> GAP g2 (gate): prove it, wherever the changed digit sits.
  simp only [valid, codeSum_eq, sumFrom_append, sumFrom_cons, beq_iff_eq] at h ⊢
  apply Bool.eq_false_iff.mpr
  intro h2
  simp only [beq_iff_eq] at h2
  exact hab (weigh_inj (flipN pre.length false) a ha b hb (by omega))
  -- <<< GAP g2

/-- Swapping two neighbouring digits of a valid barcode makes it fail the check, unless the two
digits are equal or 5 apart. -/
theorem swap_detected (pre post : List Nat) (a b : Nat) (ha : a < 10) (hb : b < 10) (hab : a ≠ b)
    (h5 : a + 5 ≠ b) (h5' : b + 5 ≠ a)
    (h : valid (pre ++ a :: b :: post) = true) : valid (pre ++ b :: a :: post) = false := by
  -- >>> GAP g3 (gate): prove it, wherever the pair sits.
  simp only [valid, codeSum_eq, sumFrom_append, sumFrom_cons, Bool.not_not, beq_iff_eq] at h ⊢
  apply Bool.eq_false_iff.mpr
  intro h2
  simp only [beq_iff_eq] at h2
  rcases weigh_swap (flipN pre.length false) a ha b hb (by omega) with e | e | e
  · exact hab e
  · exact h5 e
  · exact h5' e
  -- <<< GAP g3

/-- The exception is real: some valid barcode stays valid when a 0 and a 5 next to each other swap. -/
theorem swap_missed : ∃ pre post : List Nat,
    valid (pre ++ [0, 5] ++ post) = true ∧ valid (pre ++ [5, 0] ++ post) = true := by
  -- >>> GAP g4 (gate): name the digits around the pair, and let Lean check both sums.
  exact ⟨[5], [], by decide, by decide⟩
  -- <<< GAP g4

end ShelfCodes
