-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# HypAnd
Core (code) for lesson 44-03: `hyp` closes a goal only with a hypothesis of exactly that type.
`hyp_and` also looks one level inside each hypothesis that is a conjunction. The tactic's
skeleton is supplied; you write the search it calls for each hypothesis. With it and `split_and`,
can the chapter's opening question be answered by a search?
-/
namespace HypAnd
open Lean Meta Elab Tactic

/-- Replace a goal `A ∧ B` by the goals `A` (named `left`) and `B` (named `right`). -/
elab "split_and" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← whnf (← goal.getType)
  if target.isAppOfArity ``And 2 then
    let left ← mkFreshExprMVar (target.getArg! 0) (userName := `left)
    let right ← mkFreshExprMVar (target.getArg! 1) (userName := `right)
    goal.assign (← mkAppM ``And.intro #[left, right])
    replaceMainGoal [left.mvarId!, right.mvarId!]
  else
    throwError m!"split_and: the goal is not a conjunction:{indentExpr target}"

/-! ## The search: yours -/

/-- A proof of `target` made from the hypothesis `decl`: the hypothesis itself, if its type is
`target`; one half of it, if its type is a conjunction `p ∧ q` and that half is `target`;
otherwise `none`. -/
def fromHyp (decl : LocalDecl) (target : Expr) : MetaM (Option Expr) := do
  -- >>> GAP s1 (core): compare the hypothesis, then each half of a conjunction, with `target`.
  let ty := decl.type
  if ← isDefEq ty target then
    return some decl.toExpr
  else if ty.isAppOfArity ``And 2 then
    if ← isDefEq (ty.getArg! 0) target then
      return some (← mkAppM ``And.left #[decl.toExpr])
    else if ← isDefEq (ty.getArg! 1) target then
      return some (← mkAppM ``And.right #[decl.toExpr])
    else
      return none
  else
    return none
  -- <<< GAP s1

/-! ## The tactic: supplied, read only -/

/-- Close the main goal with a hypothesis, or with one half of a hypothesis that is a conjunction.
The skeleton of lesson 44-03: work in the main goal's context, ask `fromHyp` about each
hypothesis, check what it found against the goal, and only then fill the goal. -/
elab "hyp_and" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  let found ← (← getLCtx).findDeclM? fun decl => do
    if decl.isImplementationDetail then return none
    fromHyp decl target
  match found with
  | some proof =>
    let proved ← inferType proof
    if ← isDefEq proved target then
      goal.assign proof
      replaceMainGoal []
    else
      throwError m!"hyp_and: the term found proves{indentExpr proved}\nbut the goal is{indentExpr target}"
  | none => throwError m!"hyp_and: no hypothesis, and no half of one, has type{indentExpr target}"

/-- The chapter's opening statement, proved by search. -/
theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  -- >>> GAP g1 (core): a proof that uses your tactic.
  intro h
  split_and
  · hyp_and
  · hyp_and
  -- <<< GAP g1

/-- A goal that one hypothesis closes as it stands. -/
theorem keep_second (p q : Prop) (_hp : p) (hq : q) : q := by
  -- >>> GAP g2 (core): your tactic, once.
  hyp_and
  -- <<< GAP g2

end HypAnd
