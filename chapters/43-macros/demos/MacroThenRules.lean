-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MacroThenRules
Lesson 43-03: a tactic `close_eq` declared with `macro`, then given a second rule with
`macro_rules`. Two goals: one only the second rule closes, one only the macro's own rule closes.
Which rule built each proof? Outputs pinned with `#guard_msgs`.
-/
namespace MacroThenRules

/-- `close_eq` stands for `rfl`. -/
macro "close_eq" : tactic => `(tactic| rfl)

macro_rules
  | `(tactic| close_eq) => `(tactic| assumption)

theorem from_hyp (p : Prop) (hp : p) : p := by close_eq

theorem from_rfl (n : Nat) : n + 0 = n := by close_eq

/--
info: theorem MacroThenRules.from_hyp : ∀ (p : Prop), p → p :=
fun p hp => hp
-/
#guard_msgs in
#print from_hyp

/--
info: theorem MacroThenRules.from_rfl : ∀ (n : Nat), n + 0 = n :=
fun n => Eq.refl (n + 0)
-/
#guard_msgs in
#print from_rfl

end MacroThenRules
