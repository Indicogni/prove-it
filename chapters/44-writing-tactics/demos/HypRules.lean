-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# HypRules
`hyp` again, declared in two parts: `syntax` gives the shape, and `elab_rules` gives it a meaning.
A second `elab_rules` adds another meaning to the same shape, for the goal `True`. Which rule
proves `tt`, and whose message do you see when neither rule fits?
-/
namespace HypRules
open Lean Meta Elab Tactic

/-- The shape: the word `hyp`, as a tactic. It has no meaning until a rule gives it one. -/
syntax "hyp" : tactic

-- The first meaning: close the main goal with a hypothesis whose type is the goal.
elab_rules : tactic
  | `(tactic| hyp) => withMainContext do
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

-- A second meaning for the same shape: close the goal `True` with `True.intro`.
elab_rules : tactic
  | `(tactic| hyp) => withMainContext do
    let goal ← getMainGoal
    let target ← goal.getType
    if ← isDefEq target (mkConst ``True) then
      goal.assign (mkConst ``True.intro)
      replaceMainGoal []
    else
      throwError m!"hyp: the goal is not True:{indentExpr target}"

theorem keep_first (p q : Prop) : p → q → p := by
  intro hp _hq
  hyp

theorem tt : True := by
  hyp

/--
info: theorem HypRules.tt : True :=
True.intro
-/
#guard_msgs in
#print tt

/--
error: hyp: no hypothesis has type
  q
-/
#guard_msgs in
example (p q : Prop) (hp : p) : q := by
  hyp

end HypRules
