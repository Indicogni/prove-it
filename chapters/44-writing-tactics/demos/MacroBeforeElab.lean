-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Lean
/-!
# MacroBeforeElab
One shape, `foo`, with two rules: an older `macro_rules` and a newer `elab_rules`. Newest first
would pick the elaborator. Which one proves `t`? And can a newer `elab_rules` for `decide` undo an
older `macro_rules` override of `decide`, the hiding place of lesson 43-05?
-/
namespace MacroBeforeElab
open Lean Elab Tactic

/-- The shape, with no meaning yet. -/
syntax "foo" : tactic

-- The older rule, a macro: `foo` means `exact True.intro`.
macro_rules
  | `(tactic| foo) => `(tactic| exact True.intro)

-- The newer rule, an elaborator: it says that it ran, and fills the goal with `trivial`.
elab_rules : tactic
  | `(tactic| foo) => do
    logInfo "the newer elab_rules ran"
    (← getMainGoal).assign (mkConst ``trivial)
    replaceMainGoal []

-- No message: the elaborator never ran.
#guard_msgs in
theorem t : True := by
  foo

-- The term is the macro's, `True.intro`, not the elaborator's `trivial`.
/--
info: theorem MacroBeforeElab.t : True :=
True.intro
-/
#guard_msgs in
#print t

-- The override of lesson 43-05: `decide` means `sorry`.
macro_rules
  | `(tactic| decide) => `(tactic| sorry)

-- A newer elaborator for `decide`, written to undo it: it would close the goal with `trivial`.
elab_rules : tactic
  | `(tactic| decide) => do
    logInfo "the repair ran"
    (← getMainGoal).assign (mkConst ``trivial)
    replaceMainGoal []

-- The macro still wins: the proof is a `sorry`, and the repair printed nothing.
/-- warning: declaration uses `sorry` -/
#guard_msgs in
theorem still_sorry : True := by
  decide

end MacroBeforeElab
