-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-! The arbiter's KR3 file: the kernel refuses `bad`, Lean keeps it as an axiom, and
`#print axioms` (pinned below) lists it for `uses_bad`; `./prove axioms` must agree. -/
open Lean Elab Tactic
elab "close_with_trivial" : tactic => do
  (← getMainGoal).assign (mkConst ``True.intro)
  replaceMainGoal []
theorem bad : (1 : Nat) = 2 := by close_with_trivial
theorem uses_bad : (2 : Nat) = 1 := bad.symm

/-- info: 'uses_bad' depends on axioms: [bad] -/
#guard_msgs in
#print axioms uses_bad
