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
  x.1 + y.2 = y.1 + x.2
-- <<< GAP s1

/-- Your relation is reflexive, symmetric and transitive (lesson 41-00). -/
theorem intRel_equiv : Equivalence IntRel := by
  -- >>> GAP g1 (gate): your relation is an equivalence.
  constructor
  · intro x
    unfold IntRel
    omega
  · intro x y h
    unfold IntRel at *
    omega
  · intro x y z h₁ h₂
    unfold IntRel at *
    omega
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
  unfold IntRel
  omega
  -- <<< GAP g2

/-- Adding the same number to both parts of a pair does not change the integer it stands for. -/
theorem rel_family : ∀ a b k : Nat, IntRel (a, b) (a + k, b + k) := by
  -- >>> GAP g3 (gate): every pair is related to its shifts.
  intro a b k
  unfold IntRel
  omega
  -- <<< GAP g3

/-- Two pairs with the same sum need not stand for the same integer: 2 is not −2. -/
theorem kill_sum : ¬ IntRel (2, 0) (0, 2) := by
  -- >>> GAP g4 (gate): `(2, 0)` and `(0, 2)` are not related.
  intro h
  unfold IntRel at h
  omega
  -- <<< GAP g4

/-- −1 is not −2, although `0 - 1` and `0 - 2` are both 0 in `Nat`. -/
theorem kill_trunc : ¬ IntRel (0, 1) (0, 2) := by
  -- >>> GAP g5 (gate): `(0, 1)` and `(0, 2)` are not related.
  intro h
  unfold IntRel at h
  omega
  -- <<< GAP g5

/-- No positive integer is zero. -/
theorem kill_family : ∀ a : Nat, ¬ IntRel (a + 1, 0) (0, 0) := by
  -- >>> GAP g6 (gate): no positive integer is related to zero.
  intro a h
  unfold IntRel at h
  omega
  -- <<< GAP g6

/-- Addition is well defined: related summands give related sums. The arguments come in the order
of `Quotient.lift₂`'s obligation: the first summands, then the second ones. -/
theorem add_respects (a₁ b₁ a₂ b₂ : Nat × Nat) (ha : IntRel a₁ a₂) (hb : IntRel b₁ b₂) :
    IntRel (a₁.1 + b₁.1, a₁.2 + b₁.2) (a₂.1 + b₂.1, a₂.2 + b₂.2) := by
  -- >>> GAP g7 (gate): related summands give related sums.
  unfold IntRel at *
  show a₁.1 + b₁.1 + (a₂.2 + b₂.2) = a₂.1 + b₂.1 + (a₁.2 + b₁.2)
  omega
  -- <<< GAP g7

/-- Addition of integers: add the pairs part by part, then take the class. -/
-- >>> GAP s2 (gate): addition of two integers.
noncomputable def add : MyInt → MyInt → MyInt :=
  fun x y => mk ((Classical.choose (Quotient.exists_rep x)).1 + (Classical.choose (Quotient.exists_rep y)).1,
    (Classical.choose (Quotient.exists_rep x)).2 + (Classical.choose (Quotient.exists_rep y)).2)
-- <<< GAP s2

/-- Negation of integers: swap the two parts of a pair, then take the class. -/
-- >>> GAP s3 (gate): the negation of an integer.
def neg : MyInt → MyInt :=
  Quotient.lift (fun a => mk (a.2, a.1))
    (fun a b h => by
      have h' : IntRel a b := h
      apply Quotient.sound
      show IntRel (a.2, a.1) (b.2, b.1)
      unfold IntRel at *
      show a.2 + b.1 = b.2 + a.1
      omega)
-- <<< GAP s3

-- >>> GAP helpers (gate): your lemmas, and the six statements the README names.
/-- Addition on two classes computes from any two members. -/
theorem add_mk (a b : Nat × Nat) : add (mk a) (mk b) = mk (a.1 + b.1, a.2 + b.2) := by
  show mk _ = mk _
  apply Quotient.sound
  apply add_respects
  · exact Quotient.exact (Classical.choose_spec (Quotient.exists_rep (mk a)))
  · exact Quotient.exact (Classical.choose_spec (Quotient.exists_rep (mk b)))

/-- Negation on a class computes from any member. -/
theorem neg_mk (a : Nat × Nat) : neg (mk a) = mk (a.2, a.1) := by
  rfl

/-- Addition of integers is commutative. -/
theorem add_comm (x y : MyInt) : add x y = add y x := by
  induction x using Quotient.ind with
  | _ a =>
    induction y using Quotient.ind with
    | _ b =>
      show add (mk a) (mk b) = add (mk b) (mk a)
      rw [add_mk, add_mk]
      apply Quotient.sound
      show IntRel (a.1 + b.1, a.2 + b.2) (b.1 + a.1, b.2 + a.2)
      unfold IntRel
      show a.1 + b.1 + (b.2 + a.2) = b.1 + a.1 + (a.2 + b.2)
      omega

/-- Zero is a right identity for addition. -/
theorem add_zero (x : MyInt) : add x zero = x := by
  induction x using Quotient.ind with
  | _ a =>
    show add (mk a) (mk (0, 0)) = mk a
    rw [add_mk]
    apply Quotient.sound
    show IntRel (a.1 + 0, a.2 + 0) a
    unfold IntRel
    omega

/-- Every integer plus its negation is zero. -/
theorem add_neg (x : MyInt) : add x (neg x) = zero := by
  induction x using Quotient.ind with
  | _ a =>
    show add (mk a) (neg (mk a)) = mk (0, 0)
    rw [neg_mk, add_mk]
    apply Quotient.sound
    show IntRel (a.1 + a.2, a.2 + a.1) (0, 0)
    unfold IntRel
    show a.1 + a.2 + 0 = 0 + (a.2 + a.1)
    omega

/-- Zero and one are different integers: the quotient did not collapse. -/
theorem zero_ne_one : zero ≠ one := by
  intro h
  have h' : IntRel (0, 0) (1, 0) := Quotient.exact h
  unfold IntRel at h'
  omega
-- <<< GAP helpers

end IntQuot
