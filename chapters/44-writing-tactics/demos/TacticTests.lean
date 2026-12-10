-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# TacticTests
`hyp_or_admit` closes a goal with a matching hypothesis, and when none matches it admits the
goal so that the rest of the file keeps checking. Two tests of it follow. The first checks that
the tactic prints no error; the second asks for the axioms of a theorem it proved. Which test
notices the admitted goal?
-/
namespace TacticTests
open Lean Meta Elab Tactic

/-- Close the goal with a hypothesis of the same type; if there is none, admit the goal. -/
elab "hyp_or_admit" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  let found ← (← getLCtx).findDeclM? fun decl => do
    if decl.isImplementationDetail then return none
    if ← isDefEq decl.type target then return some decl.toExpr else return none
  match found with
  | some proof => goal.assign proof
  | none => goal.admit
  replaceMainGoal []

-- Test 1: no error printed (warnings dropped).
#guard_msgs (drop warning) in
theorem looks_fine (p q : Prop) (hp : p) : q := by
  hyp_or_admit

-- Test 2: the axioms of the same theorem.
/-- info: 'TacticTests.looks_fine' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms looks_fine

end TacticTests
