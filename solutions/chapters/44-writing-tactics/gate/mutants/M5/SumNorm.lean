-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# SumNorm
Gate 44: a tactic `sum_norm` that proves equations between sums of natural numbers. A sum is
built with `+` from numerals and atoms (any term of type `Nat` that is neither a sum nor a
numeral). Can your tactic decide, from the two sides alone, that they are equal after reordering
the atoms and adding the numerals, and hand the kernel a proof it checks? The file says nothing
about `*`, `-` or other types of numbers, and nothing about atoms that are equal only after a
definition is unfolded.
-/
namespace SumNorm
open Lean Meta Elab Tactic

/-- A sum of natural numbers as data: numbered atoms, numerals, and `+`. -/
inductive SumTerm where
  | atom (i : Nat)
  | num (n : Nat)
  | add (a b : SumTerm)
  deriving Repr, ToExpr

/-- The number a `SumTerm` stands for, given a value for each atom (an atom past the end is 0). -/
def SumTerm.denote (ρ : List Nat) : SumTerm → Nat
  | SumTerm.atom i => ρ.getD i 0
  | SumTerm.num n => n
  | SumTerm.add a b => a.denote ρ + b.denote ρ

-- >>> GAP helpers (gate): your normal form, its soundness theorem and your reifier.

/-! ### The normal form: the numerals added up, the atoms in increasing order -/

/-- Put atom index `i` into a list sorted in increasing order, keeping it sorted. -/
def insertAtom (i : Nat) : List Nat → List Nat
  | [] => [i]
  | j :: js => if i ≤ j then i :: j :: js else j :: insertAtom i js

/-- Merge the indices of `xs` into `ys`, one at a time. -/
def mergeAtoms : List Nat → List Nat → List Nat
  | [], ys => ys
  | x :: xs, ys => insertAtom x (mergeAtoms xs ys)

/-- The numeral part of a sum: all its numerals added up. -/
def SumTerm.numPart : SumTerm → Nat
  | SumTerm.atom _ => 0
  | SumTerm.num n => n
  | SumTerm.add a b => a.numPart + b.numPart

/-- The atom part of a sum: the index of each atom, once per occurrence, in increasing order. -/
def SumTerm.atomPart : SumTerm → List Nat
  | SumTerm.atom i => [i]
  | SumTerm.num _ => []
  | SumTerm.add a b => a.atomPart ++ b.atomPart

/-- The check the tactic runs: the same numeral part and the same atom part. -/
def SumTerm.same (a b : SumTerm) : Bool :=
  a.numPart == b.numPart && a.atomPart == b.atomPart

/-! ### Soundness -/

/-- The sum of the values of a list of atoms. -/
def atomSum (ρ : List Nat) : List Nat → Nat
  | [] => 0
  | i :: is => ρ.getD i 0 + atomSum ρ is

/-- Inserting an atom adds its value. -/
theorem atomSum_insert (ρ : List Nat) (i : Nat) :
    ∀ js : List Nat, atomSum ρ (insertAtom i js) = ρ.getD i 0 + atomSum ρ js
  | [] => rfl
  | j :: js => by
    by_cases h : i ≤ j
    · simp [insertAtom, h, atomSum]
    · simp [insertAtom, h, atomSum, atomSum_insert ρ i js]
      omega

/-- Merging two lists of atoms adds their values. -/
theorem atomSum_merge (ρ : List Nat) :
    ∀ xs ys : List Nat, atomSum ρ (mergeAtoms xs ys) = atomSum ρ xs + atomSum ρ ys
  | [], ys => by simp [mergeAtoms, atomSum]
  | x :: xs, ys => by
    simp [mergeAtoms, atomSum, atomSum_insert, atomSum_merge ρ xs ys]
    omega

/-- Appending two lists of atoms adds their values. -/
theorem atomSum_append (ρ : List Nat) :
    ∀ xs ys : List Nat, atomSum ρ (xs ++ ys) = atomSum ρ xs + atomSum ρ ys
  | [], ys => by simp [atomSum]
  | x :: xs, ys => by
    simp [atomSum, atomSum_append ρ xs ys]
    omega

/-- A sum is its numeral part plus the values of its atoms. -/
theorem denote_eq (ρ : List Nat) :
    ∀ t : SumTerm, t.denote ρ = t.numPart + atomSum ρ t.atomPart
  | SumTerm.atom i => by simp [SumTerm.denote, SumTerm.numPart, SumTerm.atomPart, atomSum]
  | SumTerm.num n => by simp [SumTerm.denote, SumTerm.numPart, SumTerm.atomPart, atomSum]
  | SumTerm.add a b => by
    simp [SumTerm.denote, SumTerm.numPart, SumTerm.atomPart, atomSum_append, denote_eq ρ a,
      denote_eq ρ b]
    omega

/-- Soundness: when the check says `true`, the two sums are equal, whatever the atoms are. -/
theorem sound (ρ : List Nat) (a b : SumTerm) (h : a.same b = true) :
    a.denote ρ = b.denote ρ := by
  simp [SumTerm.same] at h
  rw [denote_eq ρ a, denote_eq ρ b, h.1, h.2]

/-! ### Reading a goal -/

/-- The index of `e` in the table of atoms seen so far, adding it if it is new. -/
def atomIndex (e : Expr) : StateT (Array Expr) MetaM Nat := do
  let atoms ← get
  match ← atoms.findIdxM? (fun a => isDefEq a e) with
  | some i => return i
  | none =>
    set (atoms.push e)
    return atoms.size

/-- Read a natural number built with `+` as a `SumTerm`; a numeral is `num`, anything else an atom. -/
def reify : Expr → StateT (Array Expr) MetaM SumTerm
  | Expr.app (Expr.app (Expr.app (Expr.app (Expr.app (Expr.app
      (Expr.const ``HAdd.hAdd _) _) _) _) _) a) b => do
    return SumTerm.add (← reify a) (← reify b)
  | e => do
    match e.nat? with
    | some n => return SumTerm.num n
    | none => return SumTerm.atom (← atomIndex e)
-- <<< GAP helpers

-- >>> GAP s1 (gate): the tactic `sum_norm`.
elab "sum_norm" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← instantiateMVars (← goal.getType)
  match target with
  | Expr.app (Expr.app (Expr.app (Expr.const ``Eq _) (Expr.const ``Nat [])) lhs) rhs =>
    let (a, atoms) ← (reify lhs).run #[]
    let (b, atoms) ← (reify rhs).run atoms
    if a.same b then
      let ρ ← mkListLit (mkConst ``Nat) atoms.toList
      let proof := mkApp4 (mkConst ``sound) ρ (toExpr a) (toExpr b) (← mkEqRefl (toExpr true))
      if ← isDefEq (← inferType proof) target then
        goal.assign proof
        replaceMainGoal []
      else
        throwError m!"sum_norm: the proof term does not have the goal's type:{indentExpr target}"
    else
      goal.admit
      replaceMainGoal []
  | _ =>
    goal.admit
    replaceMainGoal []
-- <<< GAP s1

/-- Two atoms and two numerals, regrouped and reordered. -/
theorem t1 (x y : Nat) : x + 2 + y + 3 = y + (x + 5) := by
  -- >>> GAP g1 (gate): use your tactic.
  sum_norm
  -- <<< GAP g1

/-- The same atom twice on each side. -/
theorem t2 (x : Nat) : x + x + 1 = 1 + x + x := by
  -- >>> GAP g2 (gate): use your tactic.
  sum_norm
  -- <<< GAP g2

/-- Numerals only. -/
theorem t3 : 2 + 3 = 5 := by
  -- >>> GAP g3 (gate): use your tactic.
  sum_norm
  -- <<< GAP g3

/-- An atom that is an application, and a `+ 0`. -/
theorem t4 (f : Nat → Nat) (a b : Nat) : f a + (b + f a) + 0 = b + f a + f a := by
  -- >>> GAP g4 (gate): use your tactic.
  sum_norm
  -- <<< GAP g4

/-- Three atoms, nested to the right on one side and to the left on the other. -/
theorem t5 (x y z : Nat) : x + (y + (z + 4)) = 1 + z + 3 + y + x := by
  -- >>> GAP g5 (gate): use your tactic.
  sum_norm
  -- <<< GAP g5

end SumNorm
