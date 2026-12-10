-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# OpenBinders
A tactic that opens the first binder of the main goal, as `intro` does, and reports what the new
goal holds. `goal.intro n` makes a new goal with one more hypothesis; that hypothesis exists only
in the new goal's local context. Whose context must the report run in, and why does the new goal
go onto the goal list?
-/
namespace OpenBinders
open Lean Meta Elab Tactic

/-- Open the first binder of the main goal, and report the new hypothesis and the new target. -/
elab "open_one" : tactic => withMainContext do
  let goal ← getMainGoal
  match ← goal.getType with
  | Expr.forallE n _ _ _ =>
    let (h, next) ← goal.intro n
    replaceMainGoal [next]
    next.withContext do
      logInfo m!"new hypothesis: {Expr.fvar h} : {← inferType (Expr.fvar h)}\nnew target: {← next.getType}"
  | _ => throwError m!"open_one: the goal is neither a ∀ nor an →:{indentExpr (← goal.getType)}"

-- The hook in its closed form, opened twice.
/--
info: new hypothesis: p : Prop
new target: ∀ (q : Prop), p ∧ q → q ∧ p
---
info: new hypothesis: q : Prop
new target: p ∧ q → q ∧ p
-/
#guard_msgs in
example : ∀ p q : Prop, p ∧ q → q ∧ p := by
  open_one
  open_one
  intro h
  exact And.intro h.2 h.1

end OpenBinders
