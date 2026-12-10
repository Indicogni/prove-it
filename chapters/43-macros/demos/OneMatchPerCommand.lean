-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OneMatchPerCommand
Lesson 43-03: the two rules of `demos/RuleOrder.lean`, `rfl` and `assumption`, written as two
alternatives of one `macro_rules` command instead of two commands. What does Lean say about the
command, and which rule runs on a goal that only `assumption` can close? Outputs pinned with
`#guard_msgs`.
-/
namespace OneMatchPerCommand

/-- A tactic whose meaning the rules below give. -/
syntax "close_both" : tactic

/-- error: redundant alternative #2 -/
#guard_msgs in
macro_rules
  | `(tactic| close_both) => `(tactic| rfl)
  | `(tactic| close_both) => `(tactic| assumption)

/--
error: Tactic `rfl` failed: Expected the goal to be a binary relation

Hint: Reflexivity tactics can only be used on goals of the form `x ~ x` or `R x x`

p : Prop
hp : p
⊢ p
-/
#guard_msgs in
theorem by_hyp (p : Prop) (hp : p) : p := by close_both

end OneMatchPerCommand
