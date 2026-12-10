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
-- <<< GAP helpers

-- >>> GAP s1 (gate): the tactic `append_norm`.
elab "append_norm" : tactic => withMainContext do
  let goal ← getMainGoal
  match Lean.Parser.runParserCategory (← getEnv) `term "by simp" with
  | Except.ok stx =>
    let proof ← Lean.Elab.Term.elabTermAndSynthesize stx (some (← goal.getType))
    goal.assign proof
    replaceMainGoal []
  | Except.error e => throwError e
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
