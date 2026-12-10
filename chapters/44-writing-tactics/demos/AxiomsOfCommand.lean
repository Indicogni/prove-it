-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Lean
/-!
# AxiomsOfCommand
Lesson 44-05, deeper fold. Read-only: a command is not taught in this course. A tactic is an
`elab` whose category is `tactic`; a command is an `elab` whose category is `command`, and it runs
in `CommandElabM`, one layer above `TermElabM`. `#axioms_of n` prints the axioms the proof of `n`
rests on, as `#print axioms` does, and refuses a name that is not a theorem. Which lines of its
body come from the tactics of 44-02 and 44-03, and which are new?
-/
namespace AxiomsOfCommand
open Lean Elab Command

/-- `#axioms_of n`: the axioms the proof of the theorem `n` rests on, sorted as text. -/
elab "#axioms_of " n:ident : command => do
  let name ← liftCoreM (realizeGlobalConstNoOverloadWithInfo n)
  let info ← getConstInfo name
  unless info.isTheorem do
    throwError "#axioms_of: {name} is not a theorem"
  let axioms ← liftCoreM (collectAxioms name)
  let sorted := axioms.qsort (·.toString < ·.toString)
  logInfo m!"{name} rests on {sorted.toList}"

theorem two_add_two : 2 + 2 = 4 := by
  decide

theorem em_or (p : Prop) : p ∨ ¬p := by
  exact Classical.em p

def four : Nat := 4

/-- info: AxiomsOfCommand.two_add_two rests on [] -/
#guard_msgs in
#axioms_of two_add_two

/-- info: AxiomsOfCommand.em_or rests on [Classical.choice, Quot.sound, propext] -/
#guard_msgs in
#axioms_of em_or

/-- error: #axioms_of: AxiomsOfCommand.four is not a theorem -/
#guard_msgs in
#axioms_of four

end AxiomsOfCommand
