-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
import Lean
/-!
# PropClose
AI item 44-ai1. A teammate asked an assistant for a tactic that closes the small "glue" goals the
team keeps writing: introduce the hypotheses, split the conjunctions, and use a hypothesis or one
side of one. The assistant's tactic and its proofs are copied unchanged from
`output/PropClose.lean.txt`. Its message says every test passes. Which of these theorems are
proved? The file says nothing about `∨`, `¬`, `↔` or goals that need a hypothesis applied to
another.
-/
namespace PropClose
open Lean Meta Elab Tactic

-- The assistant's tactic, copied unchanged.
-- >>> GAP s1 (ai): the assistant's tactic, as delivered. -- @shipped
/-- A proof of `target` from `proof`, or from a side of it, a side of a side, and so on, when
`proof` proves a conjunction. -/
def project : Nat → Expr → Expr → MetaM (Option Expr)
  | 0, _, _ => do
    return none
  | fuel + 1, proof, target => do
    let type ← inferType proof
    if ← isDefEq type target then
      return some proof
    else
      match type with
      | Expr.app (Expr.app (Expr.const ``And _) _) _ =>
        match ← project fuel (← mkAppM ``And.left #[proof]) target with
        | some found => return some found
        | none => project fuel (← mkAppM ``And.right #[proof]) target
      | _ => return none

/-- A proof of `target` from a hypothesis, or from a side of a hypothesis that is a `∧`, at any
depth. -/
def findProof (target : Expr) : MetaM (Option Expr) := do
  (← getLCtx).findDeclM? fun decl => do
    if decl.isImplementationDetail then return none
    project 16 decl.toExpr target

/-- Introduce the arrows, split each `∧`, and close what is left from the hypotheses. A goal it
cannot close stops the tactic with a message that shows it. -/
def propClose : Nat → MVarId → MetaM Unit
  | 0, goal => do
    throwError m!"prop_close: gave up, the goal is too deep:{indentExpr (← goal.getType)}"
  | fuel + 1, goal => goal.withContext do
    match ← goal.getType with
    | Expr.forallE n _ _ _ =>
      let (_, next) ← goal.intro n
      propClose fuel next
    | Expr.app (Expr.app (Expr.const ``And _) a) b =>
      let left ← mkFreshExprMVar a (userName := `left)
      let right ← mkFreshExprMVar b (userName := `right)
      goal.assign (← mkAppM ``And.intro #[left, right])
      propClose fuel left.mvarId!
      propClose fuel right.mvarId!
    | target =>
      match ← findProof target with
      | some proof => goal.assign proof
      | none => throwError m!"prop_close: no hypothesis, or side of one, proves{indentExpr target}"

-- `prop_close`: close a goal built from `→` and `∧` with the hypotheses it introduces.
elab "prop_close" : tactic => withMainContext do
  propClose 32 (← getMainGoal)
  replaceMainGoal []
-- <<< GAP s1

#guard_msgs (drop warning) in
/-- Swap the sides of a conjunction. -/
theorem swap (p q : Prop) : p ∧ q → q ∧ p := by
  -- >>> GAP g1 (ai): the assistant's proof, as delivered. -- @shipped
  prop_close
  -- <<< GAP g1

#guard_msgs (drop warning) in
/-- Keep the first of two hypotheses. -/
theorem keep_left (p q : Prop) : p → q → p := by
  -- >>> GAP g2 (ai): the assistant's proof, as delivered. -- @shipped
  prop_close
  -- <<< GAP g2

#guard_msgs (drop warning) in
/-- Pair two hypotheses. -/
theorem pair (p q : Prop) : p → q → p ∧ q := by
  -- >>> GAP g3 (ai): the assistant's proof, as delivered. -- @shipped
  prop_close
  -- <<< GAP g3

#guard_msgs (drop warning) in
/-- A conjunction and a third hypothesis. -/
theorem two_hyps (p q r : Prop) : p ∧ q → r → r ∧ p := by
  -- >>> GAP g4 (ai): the assistant's proof, as delivered. -- @shipped
  prop_close
  -- <<< GAP g4

#guard_msgs (drop warning) in
/-- The middle of a nested conjunction. -/
theorem nested (p q r : Prop) : (p ∧ q) ∧ r → q := by
  -- >>> GAP g5 (ai): the assistant's proof, as delivered. -- @shipped
  prop_close
  -- <<< GAP g5

end PropClose
