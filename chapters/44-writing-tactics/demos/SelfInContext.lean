-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# SelfInContext
`hyp` with its search as first written, before the line that skips hidden declarations. Nothing
in the theorem below has type `True`, so what can the search find?
-/
namespace SelfInContext
open Lean Meta Elab Tactic

/-- `hyp` without the guard: every entry of the local context is tried. -/
elab "hyp" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  let found ← (← getLCtx).findDeclM? fun decl => do
    if ← isDefEq decl.type target then return some decl.toExpr else return none
  match found with
  | some proof =>
    goal.assign proof
    replaceMainGoal []
  | none => throwError m!"hyp: no hypothesis has type{indentExpr target}"

-- A theorem with no hypotheses at all.
/--
error: fail to show termination for
  SelfInContext.selfie
with errors
failed to infer structural recursion:
no parameters suitable for structural recursion

well-founded recursion cannot be used, `SelfInContext.selfie` does not take any (non-fixed) arguments
-/
#guard_msgs in
theorem selfie : True := by
  hyp

-- Core's `assumption` on the same goal: does it find `selfie_core`?
/--
error: Tactic `assumption` failed

⊢ True
-/
#guard_msgs in
theorem selfie_core : True := by
  assumption

end SelfInContext
