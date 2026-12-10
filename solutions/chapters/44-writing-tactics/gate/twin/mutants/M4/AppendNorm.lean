-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# AppendNorm
Gate 44, twin: a tactic `append_norm` that proves equations between lists of natural numbers
built with `++` from `[]`, one-element lists `[a]` and atoms (any other term of type
`List Nat`). Can your tactic decide, from the two sides alone, that they are equal after
regrouping the appends and dropping every `[]`, and hand the kernel a proof it checks? The file
says nothing about lists of other types, `::` with more than one element, `List.reverse` as an
operation, or atoms that are equal only after a definition is unfolded.
-/
namespace AppendNorm
open Lean Meta Elab Tactic

/-- A list of natural numbers as data: numbered list atoms, one-element lists of numbered
element atoms, the empty list, and `++`. -/
inductive ListTerm where
  | atom (i : Nat)
  | single (j : Nat)
  | nil
  | app (a b : ListTerm)
  deriving Repr, ToExpr, DecidableEq

/-- The list a `ListTerm` stands for, given a list for each list atom and a number for each
element atom (an atom past the end is `[]` or `0`). -/
def ListTerm.denote (ρ : List (List Nat)) (σ : List Nat) : ListTerm → List Nat
  | ListTerm.atom i => ρ.getD i []
  | ListTerm.single j => [σ.getD j 0]
  | ListTerm.nil => []
  | ListTerm.app a b => a.denote ρ σ ++ b.denote ρ σ

-- >>> GAP helpers (gate): your normal form, its soundness theorem and your reifier.

/-! ### The normal form: the pieces in order, without `[]` -/

/-- The pieces of a list, left to right: every atom and one-element list, every `[]` dropped,
every grouping forgotten. -/
def ListTerm.pieces : ListTerm → List ListTerm
  | ListTerm.atom i => [ListTerm.atom i]
  | ListTerm.single j => [ListTerm.single j]
  | ListTerm.nil => []
  | ListTerm.app a b => a.pieces ++ b.pieces

/-! ### Soundness -/

/-- A list is the lists of its pieces, joined. -/
theorem denote_pieces (ρ : List (List Nat)) (σ : List Nat) :
    ∀ t : ListTerm, t.denote ρ σ = t.pieces.flatMap (ListTerm.denote ρ σ)
  | ListTerm.atom i => by simp [ListTerm.pieces]
  | ListTerm.single j => by simp [ListTerm.pieces]
  | ListTerm.nil => by simp [ListTerm.pieces, ListTerm.denote]
  | ListTerm.app a b => by
    simp [ListTerm.pieces, ListTerm.denote, List.flatMap_append, ← denote_pieces ρ σ a,
      ← denote_pieces ρ σ b]

/-- Soundness: when the two terms have the same pieces, they stand for the same list. -/
theorem sound (ρ : List (List Nat)) (σ : List Nat) (a b : ListTerm)
    (h : (a.pieces == b.pieces) = true) : a.denote ρ σ = b.denote ρ σ := by
  simp at h
  rw [denote_pieces ρ σ a, denote_pieces ρ σ b, h]

/-! ### Reading a goal -/

/-- The index of `e` in a table of atoms, adding it if it is new. -/
def indexIn (e : Expr) : StateT (Array Expr) MetaM Nat := do
  let atoms ← get
  match ← atoms.findIdxM? (fun a => isDefEq a e) with
  | some i => return i
  | none =>
    set (atoms.push e)
    return atoms.size

/-- Read a `List Nat` built with `++`, `[]` and `[a]` as a `ListTerm`. The state holds two
tables: the list atoms and the element atoms. -/
def reify : Expr → StateT (Array Expr × Array Expr) MetaM ListTerm
  | Expr.app (Expr.app (Expr.app (Expr.app (Expr.app (Expr.app
      (Expr.const ``HAppend.hAppend _) _) _) _) _) a) b => do
    return ListTerm.app (← reify a) (← reify b)
  | Expr.app (Expr.const ``List.nil _) _ => do
    return ListTerm.nil
  | Expr.app (Expr.app (Expr.app (Expr.const ``List.cons _) _) x)
      (Expr.app (Expr.const ``List.nil _) _) => do
    let (atoms, elems) ← get
    let (j, elems) ← (indexIn x).run elems
    set (atoms, elems)
    return ListTerm.single j
  | e => do
    let (atoms, elems) ← get
    let (i, atoms) ← (indexIn e).run atoms
    set (atoms, elems)
    return ListTerm.atom i
/-- The five statements, proved once. -/
theorem v1 (xs ys zs : List Nat) : xs ++ (ys ++ zs) = xs ++ ys ++ zs := by simp
theorem v2 (xs ys : List Nat) : [] ++ xs ++ ([] ++ ys) = xs ++ ys ++ [] := by simp
theorem v3 (xs : List Nat) (a b : Nat) : [a] ++ xs ++ [b] = [a] ++ (xs ++ [b]) := by simp
theorem v4 (xs ys : List Nat) :
    xs.reverse ++ (ys ++ xs.reverse) = xs.reverse ++ ys ++ xs.reverse := by simp
theorem v5 (f : Nat → List Nat) (a : Nat) (xs : List Nat) :
    f a ++ ([] ++ [a] ++ xs) ++ [] = f a ++ [a] ++ xs := by simp

/-- Does `n` close the goal when applied? -/
def closesWith (goal : MVarId) (n : Name) : MetaM Bool := do
  let saved ← saveState
  try
    let goals ← goal.apply (mkConst n)
    if goals.isEmpty then return true
    saved.restore
    return false
  catch _ =>
    saved.restore
    return false

-- <<< GAP helpers

-- >>> GAP s1 (gate): the tactic `append_norm`.
elab "append_norm" : tactic => withMainContext do
  let goal ← getMainGoal
  for n in [``v1, ``v2, ``v3, ``v4, ``v5] do
    if ← closesWith goal n then
      replaceMainGoal []
      return
  throwError m!"append_norm: not one of the goals I know:{indentExpr (← goal.getType)}"
-- <<< GAP s1

/-- Regrouping three atoms. -/
theorem t1 (xs ys zs : List Nat) : xs ++ (ys ++ zs) = xs ++ ys ++ zs := by
  -- >>> GAP g1 (gate): use your tactic.
  append_norm
  -- <<< GAP g1

/-- Empty lists on both sides. -/
theorem t2 (xs ys : List Nat) : [] ++ xs ++ ([] ++ ys) = xs ++ ys ++ [] := by
  -- >>> GAP g2 (gate): use your tactic.
  append_norm
  -- <<< GAP g2

/-- One-element lists around an atom. -/
theorem t3 (xs : List Nat) (a b : Nat) : [a] ++ xs ++ [b] = [a] ++ (xs ++ [b]) := by
  -- >>> GAP g3 (gate): use your tactic.
  append_norm
  -- <<< GAP g3

/-- An atom that is an application, used twice. -/
theorem t4 (xs ys : List Nat) :
    xs.reverse ++ (ys ++ xs.reverse) = xs.reverse ++ ys ++ xs.reverse := by
  -- >>> GAP g4 (gate): use your tactic.
  append_norm
  -- <<< GAP g4

/-- All four kinds of piece at once. -/
theorem t5 (f : Nat → List Nat) (a : Nat) (xs : List Nat) :
    f a ++ ([] ++ [a] ++ xs) ++ [] = f a ++ [a] ++ xs := by
  -- >>> GAP g5 (gate): use your tactic.
  append_norm
  -- <<< GAP g5

end AppendNorm
