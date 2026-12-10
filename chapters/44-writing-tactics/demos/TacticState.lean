-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# TacticState
`TacticM` is `TermElabM` plus a context and a state of its own. What is in that state?
-/
namespace TacticState
open Lean Meta Elab Tactic

/--
info: structure Lean.Elab.Tactic.State : Type
number of parameters: 0
fields:
  Lean.Elab.Tactic.State.goals : List MVarId
constructor:
  Lean.Elab.Tactic.State.mk (goals : List MVarId) : Tactic.State
-/
#guard_msgs in
#print Lean.Elab.Tactic.State

end TacticState
