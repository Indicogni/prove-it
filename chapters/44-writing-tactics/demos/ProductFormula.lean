-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProductFormula
Products of natural numbers as data: numbered atoms and `*`, a value for each product, a normal
form (the sorted list of atom indices) and a soundness theorem. Then one equation proved by hand
the way a reflection tactic would prove it. What normal form does each side have, and which
axioms does the proof rest on, now that the atoms are numbers and not propositions?
-/
namespace ProductFormula

/-! ## Products as data -/

/-- A product of numbered atoms. -/
inductive MulTerm where
  | atom (i : Nat)
  | mul (a b : MulTerm)
  deriving Repr

/-- The value of a product, given a number for each atom (atoms past the end mean `1`). -/
def MulTerm.denote (ρ : List Nat) : MulTerm → Nat
  | MulTerm.atom i => ρ.getD i 1
  | MulTerm.mul a b => a.denote ρ * b.denote ρ

/-! ## The normal form -/

/-- Put `i` into a sorted list of atom indices, before the first index that is not smaller. -/
def insertIdx (i : Nat) : List Nat → List Nat
  | [] => [i]
  | j :: js => if i ≤ j then i :: j :: js else j :: insertIdx i js

/-- The normal form: the indices of the atoms of a product, sorted, repeats kept. -/
def MulTerm.atomsOf : MulTerm → List Nat
  | MulTerm.atom i => [i]
  | MulTerm.mul a b => a.atomsOf.foldr insertIdx b.atomsOf

/-- The product of the atoms that a list of indices names. -/
def prodIdx (ρ : List Nat) : List Nat → Nat
  | [] => 1
  | i :: is => ρ.getD i 1 * prodIdx ρ is

/-! ## Soundness: the same normal form means the same value -/

/-- Inserting an index multiplies the product by that atom. -/
theorem prodIdx_insertIdx (ρ : List Nat) (i : Nat) :
    ∀ l : List Nat, prodIdx ρ (insertIdx i l) = ρ.getD i 1 * prodIdx ρ l
  | [] => rfl
  | j :: js => by
    unfold insertIdx
    split
    · rfl
    · simp only [prodIdx, prodIdx_insertIdx ρ i js, Nat.mul_left_comm]

/-- Inserting a whole list multiplies the two products. -/
theorem prodIdx_foldr (ρ : List Nat) (m : List Nat) :
    ∀ l : List Nat, prodIdx ρ (l.foldr insertIdx m) = prodIdx ρ l * prodIdx ρ m
  | [] => by simp [prodIdx]
  | i :: is => by
    simp only [List.foldr_cons, prodIdx_insertIdx, prodIdx_foldr ρ m is, prodIdx, Nat.mul_assoc]

/-- A product's value is the product of the atoms its normal form lists. -/
theorem denote_eq (ρ : List Nat) : ∀ t : MulTerm, t.denote ρ = prodIdx ρ t.atomsOf
  | MulTerm.atom i => by simp [MulTerm.denote, MulTerm.atomsOf, prodIdx]
  | MulTerm.mul a b => by
    simp only [MulTerm.denote, MulTerm.atomsOf, prodIdx_foldr, denote_eq ρ a, denote_eq ρ b]

/-- Soundness: two products with the same normal form have the same value. -/
theorem sound (ρ : List Nat) (a b : MulTerm) (h : decide (a.atomsOf = b.atomsOf) = true) :
    a.denote ρ = b.denote ρ := by
  rw [denote_eq, denote_eq, of_decide_eq_true h]

/-! ## Reflection by hand -/

/-- `a * (b * c) = c * (a * b)`, with atoms `a` (atom 0), `b` (atom 1) and `c` (atom 2). -/
theorem rotate_by_hand (a b c : Nat) : a * (b * c) = c * (a * b) :=
  sound [a, b, c]
    (MulTerm.mul (MulTerm.atom 0) (MulTerm.mul (MulTerm.atom 1) (MulTerm.atom 2)))
    (MulTerm.mul (MulTerm.atom 2) (MulTerm.mul (MulTerm.atom 0) (MulTerm.atom 1)))
    rfl

-- The normal form of each side.
#eval (MulTerm.mul (MulTerm.atom 0) (MulTerm.mul (MulTerm.atom 1) (MulTerm.atom 2))).atomsOf -- @at lhs
#eval (MulTerm.mul (MulTerm.atom 2) (MulTerm.mul (MulTerm.atom 0) (MulTerm.atom 1))).atomsOf -- @at rhs

-- What the proof rests on.
/-- info: 'ProductFormula.rotate_by_hand' depends on axioms: [propext] -/
#guard_msgs in
#print axioms rotate_by_hand

end ProductFormula
