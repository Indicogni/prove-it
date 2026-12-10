-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MagmaLaws
The kind of question the Equational Theories Project settled millions of times: does one law about
a binary operation imply another? A magma is a type with one operation `op` and no law assumed.
One implication is proved for every magma at once; the other is refuted by one small magma, on
`Bool`, whose operation is a table of four entries.
-/
namespace MagmaLaws

/-- The left-projection law: `op x y = x` for all `x` and `y`. -/
def LeftProj (α : Type) (op : α → α → α) : Prop :=
  ∀ x y : α, op x y = x

/-- Associativity: `op (op x y) z = op x (op y z)` for all `x`, `y` and `z`. -/
def Assoc (α : Type) (op : α → α → α) : Prop :=
  ∀ x y z : α, op (op x y) z = op x (op y z)

/-- Commutativity: `op x y = op y x` for all `x` and `y`. -/
def Comm (α : Type) (op : α → α → α) : Prop :=
  ∀ x y : α, op x y = op y x

/-- In every magma, the left-projection law implies associativity. -/
theorem leftProj_assoc (α : Type) (op : α → α → α) (h : LeftProj α op) : Assoc α op := by
  intro x y z -- @at m1
  rw [h (op x y) z, h x y, h x (op y z)] -- @at m2

/-- "not and" on `Bool`: true unless both inputs are true. -/
def nand (a b : Bool) : Bool := !(a && b)

/-- Commutativity does not imply associativity: `nand` is commutative and not associative. -/
theorem comm_not_assoc : ¬ ∀ (α : Type) (op : α → α → α), Comm α op → Assoc α op := by
  intro h -- @at n1
  have hassoc := h Bool nand (by unfold Comm nand; decide) -- @at n2
  revert hassoc -- @at n3
  unfold Assoc nand -- @at n4
  decide -- @at n5

end MagmaLaws
