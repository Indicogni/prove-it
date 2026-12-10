-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IntQuot
Gate 41: the integers built from natural numbers. A pair `(a, b)` stands for the difference
`a − b`, many pairs stand for the same integer, and an integer is a whole class of such pairs: a
value of a quotient type. You write the relation that says when two pairs stand for the same
integer, addition and negation on classes, the statements of what they do, and every proof.
Nothing here defines multiplication, order or a conversion to Lean's own `Int`.
-/
namespace IntQuot

/-- When two pairs of natural numbers stand for the same integer. The pair `(a, b)` stands for
`a − b`, computed as an integer: `(5, 2)` and `(4, 1)` both stand for 3, `(0, 2)` stands for −2.
The body may use the parts `x.1`, `x.2`, `y.1`, `y.2`, numerals, arithmetic and the logic of
chapters 03 to 06. -/
-- >>> GAP s1 (gate): the two pairs stand for the same integer.
def IntRel (x y : Nat × Nat) : Prop :=
  sorry -- GAP
-- <<< GAP s1

/-- Your relation is reflexive, symmetric and transitive (lesson 41-00). -/
theorem intRel_equiv : Equivalence IntRel := by
  -- >>> GAP g1 (gate): your relation is an equivalence.
  sorry -- GAP
  -- <<< GAP g1

/-- The relation packaged with its three laws. It is an `abbrev` (`@[reducible]`),
which even the cheap reducible-level comparisons of lesson 41-04 see through. -/
abbrev intSetoid : Setoid (Nat × Nat) := ⟨IntRel, intRel_equiv⟩

/-- An integer: a whole class of pairs. -/
def MyInt : Type := Quotient intSetoid

/-- The integer a pair stands for: the class of the pair. -/
def mk (x : Nat × Nat) : MyInt := Quotient.mk intSetoid x

/-- Zero, the class of `(0, 0)`. -/
def zero : MyInt := mk (0, 0)

/-- One, the class of `(1, 0)`. -/
def one : MyInt := mk (1, 0)

/-- `(5, 2)` and `(4, 1)` both stand for 3. -/
theorem rel_ref : IntRel (5, 2) (4, 1) := by
  -- >>> GAP g2 (gate): `(5, 2)` and `(4, 1)` are related.
  sorry -- GAP
  -- <<< GAP g2

/-- Adding the same number to both parts of a pair does not change the integer it stands for. -/
theorem rel_family : ∀ a b k : Nat, IntRel (a, b) (a + k, b + k) := by
  -- >>> GAP g3 (gate): every pair is related to its shifts.
  sorry -- GAP
  -- <<< GAP g3

/-- Two pairs with the same sum need not stand for the same integer: 2 is not −2. -/
theorem kill_sum : ¬ IntRel (2, 0) (0, 2) := by
  -- >>> GAP g4 (gate): `(2, 0)` and `(0, 2)` are not related.
  sorry -- GAP
  -- <<< GAP g4

/-- −1 is not −2, although `0 - 1` and `0 - 2` are both 0 in `Nat`. -/
theorem kill_trunc : ¬ IntRel (0, 1) (0, 2) := by
  -- >>> GAP g5 (gate): `(0, 1)` and `(0, 2)` are not related.
  sorry -- GAP
  -- <<< GAP g5

/-- No positive integer is zero. -/
theorem kill_family : ∀ a : Nat, ¬ IntRel (a + 1, 0) (0, 0) := by
  -- >>> GAP g6 (gate): no positive integer is related to zero.
  sorry -- GAP
  -- <<< GAP g6

/-- Addition is well defined: related summands give related sums. The arguments come in the order
of `Quotient.lift₂`'s obligation: the first summands, then the second ones. -/
theorem add_respects (a₁ b₁ a₂ b₂ : Nat × Nat) (ha : IntRel a₁ a₂) (hb : IntRel b₁ b₂) :
    IntRel (a₁.1 + b₁.1, a₁.2 + b₁.2) (a₂.1 + b₂.1, a₂.2 + b₂.2) := by
  -- >>> GAP g7 (gate): related summands give related sums.
  sorry -- GAP
  -- <<< GAP g7

/-- Addition of integers: add the pairs part by part, then take the class. -/
-- >>> GAP s2 (gate): addition of two integers.
def add : MyInt → MyInt → MyInt :=
  sorry -- GAP
-- <<< GAP s2

/-- Negation of integers: swap the two parts of a pair, then take the class. -/
-- >>> GAP s3 (gate): the negation of an integer.
def neg : MyInt → MyInt :=
  sorry -- GAP
-- <<< GAP s3

-- >>> GAP helpers (gate): your lemmas, and the six statements the README names.
-- <<< GAP helpers

end IntQuot
