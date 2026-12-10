-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# KernelDecide
A tactic `kdecide` that proves a closed decidable statement by having the kernel compute
`decide` to `true`. Before it builds anything, it computes `decide` itself, so that a statement
that is false, or that does not compute, fails with a message instead of a kernel error. Where
does each of the two computations happen, and which one is the evidence? The file says nothing
about statements with free variables.
-/
namespace KernelDecide
open Lean Meta Elab Tactic

/-- Twice `n`. -/
def double (n : Nat) : Nat := n + n

/-- The number of entries of a list. -/
def size (xs : List Nat) : Nat := xs.length

-- >>> GAP helpers (mixed): your own definitions, if you need any.
-- <<< GAP helpers

-- >>> GAP s1 (mixed): the tactic `kdecide`.
elab "kdecide" : tactic => withMainContext do
  let goal ← getMainGoal
  match Lean.Parser.runParserCategory (← getEnv) `term "by decide" with
  | Except.ok stx =>
    let proof ← Lean.Elab.Term.elabTermAndSynthesize stx (some (← goal.getType))
    goal.assign proof
    replaceMainGoal []
  | Except.error e => throwError e
-- <<< GAP s1

/-- A greatest common divisor. -/
theorem t1 : Nat.gcd 12 18 = 6 := by
  -- >>> GAP g1 (mixed): use your tactic.
  kdecide
  -- <<< GAP g1

/-- Membership in a list. -/
theorem t2 : 3 ∈ [1, 2, 3] := by
  -- >>> GAP g2 (mixed): use your tactic.
  kdecide
  -- <<< GAP g2

/-- A definition of this file. -/
theorem t3 : double 21 = 42 := by
  -- >>> GAP g3 (mixed): use your tactic.
  kdecide
  -- <<< GAP g3

/-- A negation. -/
theorem t4 : ¬ (4 ∈ [1, 2, 3]) := by
  -- >>> GAP g4 (mixed): use your tactic.
  kdecide
  -- <<< GAP g4

end KernelDecide
