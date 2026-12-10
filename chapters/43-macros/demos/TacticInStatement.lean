-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TacticInStatement
Lesson 43-05: a tactic macro `pick_bound`, used inside a statement, in a `by` block that
builds a number rather than a proof. The statement's text names no bound. Which bound did the
stored statement get? Outputs pinned with `#guard_msgs`.
-/
namespace TacticInStatement

/-- `pick_bound` stands for `exact 0`. -/
macro "pick_bound" : tactic => `(tactic| exact 0)

theorem all_ge : ∀ n : Nat, n ≥ (by pick_bound : Nat) := by
  intro n
  omega

/-- info: TacticInStatement.all_ge (n : Nat) : n ≥ 0 -/
#guard_msgs in
#check all_ge

/-- info: 'TacticInStatement.all_ge' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms all_ge

/-- The same tactic inside a definition that a statement then uses. -/
def bound : Nat := by pick_bound

/--
info: def TacticInStatement.bound : Nat :=
0
-/
#guard_msgs in
#print bound

end TacticInStatement
