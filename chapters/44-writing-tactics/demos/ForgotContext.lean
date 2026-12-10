-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# ForgotContext
`hyp` from `examples/SplitAndHyp.lean`, with one change: the first line no longer says
`withMainContext`. The proof introduces `hp : p` and then calls it. The Infoview shows `hp : p`
in the goal. What does the tactic say, and whose message is it?
-/
namespace ForgotContext
open Lean Meta Elab Tactic

/-- `hyp`, without `withMainContext`. -/
elab "hyp" : tactic => do
  let goal ← getMainGoal
  let target ← goal.getType
  let found ← (← getLCtx).findDeclM? fun decl => do
    if decl.isImplementationDetail then return none
    if ← isDefEq decl.type target then return some decl.toExpr else return none
  match found with
  | some proof =>
    goal.assign proof
    replaceMainGoal []
  | none => throwError m!"hyp: no hypothesis has type{indentExpr target}"

theorem keep_first (p q : Prop) : p → q → p := by
  intro hp _hq
  hyp

end ForgotContext
