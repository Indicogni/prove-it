-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# AssignUnchecked
A tactic that fills every goal with `True.intro`, the proof of `True`. The goal here is `p`.
Does `assign` refuse the wrong proof? If not, who does, and where does Lean report it? And
what does a theorem that uses the refused one depend on?
-/
namespace AssignUnchecked
open Lean Meta Elab Tactic

/-- Fill the main goal with `True.intro`, whatever the goal is. -/
elab "close_with_trivial" : tactic => do
  let goal ← getMainGoal
  goal.assign (mkConst ``True.intro)
  replaceMainGoal []

theorem claim (p : Prop) (hp : p) : p := by
  close_with_trivial

/-- A theorem that uses the refused one. -/
theorem claim_again (q : Prop) (hq : q) : q := claim q hq

/-- info: 'AssignUnchecked.claim_again' depends on axioms: [claim] -/
#guard_msgs in
#print axioms claim_again

end AssignUnchecked
