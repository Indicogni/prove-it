-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Tactic.IntervalCases
/-!
# GateImports
Gate 33 imports these three modules and no others. Every tactic is declared somewhere: its syntax
is a constant of type `Lean.ParserDescr`, in the module that defines the tactic. Which of
`interval_cases`, `ring` and `linarith` do these three modules bring?
-/
namespace GateImports

/-- info: Mathlib.Tactic.intervalCases : Lean.ParserDescr -/
#guard_msgs in
#check Mathlib.Tactic.intervalCases

/-- error: Unknown identifier `Mathlib.Tactic.RingNF.ring` -/
#guard_msgs in
#check Mathlib.Tactic.RingNF.ring

/-- error: Unknown identifier `Mathlib.Tactic.linarith` -/
#guard_msgs in
#check Mathlib.Tactic.linarith

theorem split_four (a : ℕ) (h : a < 4) : a = 0 ∨ a = 1 ∨ a = 2 ∨ a = 3 := by
  interval_cases a <;> omega

end GateImports
