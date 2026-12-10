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
-- <<< GAP helpers

-- >>> GAP s1 (gate): the tactic `sum_norm`.
elab "sum_norm" : tactic => withMainContext do
  let ctx ← Simp.mkContext (simpTheorems := #[← getSimpTheorems]) (congrTheorems := ← getSimpCongrTheorems) (config := { arith := true })
  let (r, _) ← simpTargetCore (← getMainGoal) ctx
  match r with
  | none => replaceMainGoal []
  | some _ => throwError "sum_norm: simp left a goal"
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
