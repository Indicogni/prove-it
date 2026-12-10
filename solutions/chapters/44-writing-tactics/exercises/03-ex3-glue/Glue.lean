-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# Glue
Stretch for lesson 44-03: one tactic, `glue`, for goals built from `∧` and `→`. It introduces
arrows, splits conjunctions, and closes each leaf with a hypothesis or a part of one. Which true
statements built from `∧` and `→` are out of its reach?
-/
namespace Glue
open Lean Meta Elab Tactic

/-- A conjunction behind a name: `Both p q` unfolds to `p ∧ q`. -/
def Both (p q : Prop) : Prop := p ∧ q

-- >>> GAP s1 (stretch): the tactic `glue`, declared with `syntax` and `elab_rules`, and the functions it needs.
syntax "glue" : tactic

/-- A proof of `target` from `proof : ty`, looking inside conjunctions, at most `fuel` levels deep. -/
def fromHyp (fuel : Nat) (proof ty target : Expr) : MetaM (Option Expr) :=
  match fuel with
  | 0 => pure none
  | fuel + 1 => do
    if ← isDefEq ty target then
      return some proof
    else
      let ty ← whnf ty
      if ty.isAppOfArity ``And 2 then
        match ← fromHyp fuel (← mkAppM ``And.left #[proof]) (ty.getArg! 0) target with
        | some found => return some found
        | none => fromHyp fuel (← mkAppM ``And.right #[proof]) (ty.getArg! 1) target
      else
        return none

/-- One step on the main goal: introduce an arrow, split a conjunction, or close a leaf. -/
def glueStep : TacticM Unit := withMainContext do
  let goal ← getMainGoal
  let target ← whnf (← goal.getType)
  match target with
  | Expr.forallE _ _ _ _ =>
    let introduced ← goal.intro `h
    replaceMainGoal [introduced.2]
  | _ =>
    if target.isAppOfArity ``And 2 then
      let left ← mkFreshExprMVar (target.getArg! 0) (userName := `left)
      let right ← mkFreshExprMVar (target.getArg! 1) (userName := `right)
      goal.assign (← mkAppM ``And.intro #[left, right])
      replaceMainGoal [left.mvarId!, right.mvarId!]
    else
      let found ← (← getLCtx).findDeclM? fun decl => do
        if decl.isImplementationDetail then return none
        fromHyp 8 decl.toExpr decl.type target
      match found with
      | some proof =>
        goal.assign proof
        replaceMainGoal []
      | none => throwError m!"glue: no hypothesis, and no part of one, proves the leaf{indentExpr target}"

/-- Run `glueStep` until no goal is left, at most `fuel` times. -/
def glueLoop (fuel : Nat) : TacticM Unit :=
  match fuel with
  | 0 => throwError m!"glue: gave up after too many steps"
  | fuel + 1 => do
    match ← getGoals with
    | [] => return
    | _ :: _ =>
      glueStep
      glueLoop fuel

elab_rules : tactic
  | `(tactic| glue) => glueLoop 100
-- <<< GAP s1

/-- The chapter's opening statement. -/
theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  -- >>> GAP g1 (stretch): your tactic, once.
  glue
  -- <<< GAP g1

/-- Regrouping a conjunction of three. -/
theorem and_assoc' (p q r : Prop) : (p ∧ q) ∧ r → p ∧ (q ∧ r) := by
  -- >>> GAP g2 (stretch): your tactic, once.
  glue
  -- <<< GAP g2

/-- Arrows and conjunctions mixed, with a conjunction behind `Both`. -/
theorem curry_both (p q r : Prop) : Both p q → r → (r ∧ q) ∧ p := by
  -- >>> GAP g3 (stretch): your tactic, once.
  glue
  -- <<< GAP g3

end Glue
