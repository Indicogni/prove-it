-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TacticRuleKeepsGoals
Lesson 43-03: a tactic `close_or_skip` with two rules: the older is `rfl`, the newer is
`skip`, a tactic that does nothing and never fails. On a goal `rfl` would close, which rule
does Lean use, and is the goal closed? Output pinned with `#guard_msgs`.
-/
namespace TacticRuleKeepsGoals

syntax "close_or_skip" : tactic

macro_rules
  | `(tactic| close_or_skip) => `(tactic| rfl)

macro_rules
  | `(tactic| close_or_skip) => `(tactic| skip)

/--
error: unsolved goals
n : Nat
⊢ n = n
-/
#guard_msgs in
theorem n_eq_n (n : Nat) : n = n := by close_or_skip

end TacticRuleKeepsGoals
