-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# MulAc
Core exercise (math lens) for lesson 44-04. Multiplication of natural numbers is associative and
commutative, so two products of the same factors are equal however they are grouped and ordered.
The file supplies products of numbered atoms as data, their value, a normal form (the sorted list
of atom indices), a soundness theorem, a reader, and `reifySides`, which reads both sides of an
equation with one atom table. Can you write the tactic `mul_ac` that proves an equation between
two products by comparing normal forms, and leaves the rest to the kernel?
-/
namespace MulAc
open Lean Meta Elab Tactic

/-! ## Products as data -/

/-- A product of numbered atoms. -/
inductive MulTerm where
  | atom (i : Nat)
  | mul (a b : MulTerm)
  deriving Repr, ToExpr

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

/-! ## Reading a product -/

/-- The index of `e` in the table of atoms seen so far, adding it if it is new. -/
def atomIndex (e : Expr) : StateT (Array Expr) MetaM Nat := do
  let atoms ← get
  match ← atoms.findIdxM? (fun a => isDefEq a e) with
  | some i => return i
  | none =>
    set (atoms.push e)
    return atoms.size

/-- Read a product of natural numbers as a `MulTerm`; anything that is not `*` on `Nat` is an atom. -/
def reifyMul : Expr → StateT (Array Expr) MetaM MulTerm
  | Expr.app (Expr.app (Expr.app (Expr.app (Expr.app (Expr.app (Expr.const ``HMul.hMul _)
      (Expr.const ``Nat _)) _) _) _) a) b => do
    return MulTerm.mul (← reifyMul a) (← reifyMul b)
  | e => return MulTerm.atom (← atomIndex e)

/-- Read both sides of an equation with one atom table, so that a factor that occurs on both
sides gets one index. -/
def reifySides (lhs rhs : Expr) : MetaM (MulTerm × MulTerm × Array Expr) := do
  let (a, atoms) ← (reifyMul lhs).run #[]
  let (b, atoms) ← (reifyMul rhs).run atoms
  return (a, b, atoms)

/-! ## The tactic -/

-- >>> GAP s1 (core): the tactic `mul_ac`.
elab "mul_ac" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  if target.isAppOfArity ``Eq 3 then
    let (a, b, atoms) ← reifySides (target.getArg! 1) (target.getArg! 2)
    if a.atomsOf == b.atomsOf then
      let ρ ← mkListLit (mkConst ``Nat) atoms.toList
      let proof := mkApp (mkApp3 (mkConst ``sound) ρ (toExpr a) (toExpr b)) (← mkEqRefl (toExpr true))
      if ← isDefEq (← inferType proof) target then
        goal.assign proof
        replaceMainGoal []
        return
  throwError m!"mul_ac: not an equation between two products of the same factors:{indentExpr target}"
-- <<< GAP s1

/-! ## Your tactic at work -/

/-- Three factors, regrouped and reordered. -/
theorem rotate (a b c : Nat) : a * (b * c) = c * (a * b) := by
  -- >>> GAP g1 (core): your tactic.
  mul_ac
  -- <<< GAP g1

end MulAc
