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
  let target ← instantiateMVars (← goal.getType)
  let d ← mkDecide target
  match ← withTransparency TransparencyMode.default (whnf d) with
  | Expr.const ``Bool.true _ =>
    let proof := mkApp3 (mkConst ``of_decide_eq_true) target d.appArg! (← mkEqRefl (toExpr true))
    if ← isDefEq (← inferType proof) target then
      goal.assign proof
      replaceMainGoal []
    else
      throwError m!"kdecide: the proof term does not have the goal's type:{indentExpr target}"
  | Expr.const ``Bool.false _ =>
    throwError m!"kdecide: `decide` computes to `false` on{indentExpr target}"
  | _ => throwError m!"kdecide: `decide` does not compute to `true` or `false` on{indentExpr target}"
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
