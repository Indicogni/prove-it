-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# TacticApi
The functions a first tactic needs, with the types Lean gives them. Which ones run in
`TacticM`, which in `MetaM`, and which are plain functions on data?
-/
namespace TacticApi
open Lean Meta Elab Tactic

/-- info: Lean.Elab.Tactic.getMainGoal : TacticM MVarId -/
#guard_msgs in
#check getMainGoal

/-- info: Lean.MVarId.getType (mvarId : MVarId) : MetaM Expr -/
#guard_msgs in
#check MVarId.getType

/-- info: Lean.MVarId.assign {m : Type → Type} [MonadMCtx m] (mvarId : MVarId) (val : Expr) : m Unit -/
#guard_msgs in
#check MVarId.assign

/-- info: Lean.Elab.Tactic.replaceMainGoal (mvarIds : List MVarId) : TacticM Unit -/
#guard_msgs in
#check replaceMainGoal

/-- info: Lean.Elab.Tactic.withMainContext {α : Type} (x : TacticM α) : TacticM α -/
#guard_msgs in
#check withMainContext

set_option format.width 100 in
/--
info: Lean.Meta.mkFreshExprMVar (type? : Option Expr) (kind : MetavarKind := MetavarKind.natural)
  (userName : Name := Name.anonymous) : MetaM Expr
-/
#guard_msgs in
#check mkFreshExprMVar

/-- info: Lean.Expr.mvarId! : Expr → MVarId -/
#guard_msgs in
#check Expr.mvarId!

/-- info: Lean.MonadLCtx.getLCtx {m : Type → Type} [self : MonadLCtx m] : m LocalContext -/
#guard_msgs in
#check getLCtx

/--
info: Lean.LocalContext.findDeclM?.{u_1, u_2} {m : Type u_1 → Type u_2} {β : Type u_1} [Monad m] (lctx : LocalContext)
  (f : LocalDecl → m (Option β)) : m (Option β)
-/
#guard_msgs in
#check LocalContext.findDeclM?

/-- info: Lean.LocalDecl.type : LocalDecl → Expr -/
#guard_msgs in
#check LocalDecl.type

/-- info: Lean.LocalDecl.toExpr (decl : LocalDecl) : Expr -/
#guard_msgs in
#check LocalDecl.toExpr

/-- info: Lean.mkArrow (d b : Expr) : CoreM Expr -/
#guard_msgs in
#check mkArrow

-- `mkArrow` at work: the type `True → False`, built from its two sides.
/-- info: True → False -/
#guard_msgs in
#eval show MetaM Unit from do
  logInfo m!"{← mkArrow (mkConst ``True) (mkConst ``False)}"

/-- info: Lean.LocalDecl.isImplementationDetail (d : LocalDecl) : Bool -/
#guard_msgs in
#check LocalDecl.isImplementationDetail

/-- info: Lean.MVarId : Type -/
#guard_msgs in
#check MVarId

end TacticApi
