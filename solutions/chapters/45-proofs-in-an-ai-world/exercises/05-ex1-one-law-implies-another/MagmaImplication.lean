-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MagmaImplication
Warm-up for lesson 45-05: two questions of the Equational Theories Project's kind, at toy size.
Does the right-projection law imply associativity in every magma? Does associativity imply
commutativity in every magma? One answer needs a proof about every magma; the other needs one
magma. The file is about these laws only: no other law, no search over magmas.
-/
namespace MagmaImplication

/-- The right-projection law: `op x y = y` for all `x` and `y`. -/
def RightProj (α : Type) (op : α → α → α) : Prop :=
  ∀ x y : α, op x y = y

/-- Associativity: `op (op x y) z = op x (op y z)` for all `x`, `y` and `z`. -/
def Assoc (α : Type) (op : α → α → α) : Prop :=
  ∀ x y z : α, op (op x y) z = op x (op y z)

/-- Commutativity: `op x y = op y x` for all `x` and `y`. -/
def Comm (α : Type) (op : α → α → α) : Prop :=
  ∀ x y : α, op x y = op y x

/-- The left projection on `Bool`: the answer is always the first input. -/
def leftOp (a _b : Bool) : Bool := a

/-- In every magma, the right-projection law implies associativity. -/
theorem rightProj_assoc (α : Type) (op : α → α → α) (h : RightProj α op) : Assoc α op := by
  -- >>> GAP g1 (warm-up): prove it for every magma, from the law `h`.
  intro x y z
  rw [h (op x y) z, h y z, h x z]
  -- <<< GAP g1

/-- Associativity does not imply commutativity: some magma is associative and not commutative. -/
theorem assoc_not_comm : ¬ ∀ (α : Type) (op : α → α → α), Assoc α op → Comm α op := by
  -- >>> GAP g2 (warm-up): refute it with one magma; `leftOp` on `Bool` is a candidate.
  intro h
  have hcomm := h Bool leftOp (by unfold Assoc leftOp; decide)
  revert hcomm
  unfold Comm leftOp
  decide
  -- <<< GAP g2

/-- `rightProj_assoc` applied to the right projection on `Bool`, which meets the law. -/
theorem rightProj_assoc_witness : Assoc Bool (fun _ b => b) :=
  rightProj_assoc Bool (fun _ b => b) (by unfold RightProj; decide)

end MagmaImplication
