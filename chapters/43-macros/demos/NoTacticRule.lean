-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoTacticRule
Lesson 43-03: a tactic `finish_it` declared with `syntax` and given no rule at all, then used.
Compare with `NoElaborator.lean`, where a term form has no rule. Output pinned with
`#guard_msgs`.
-/
namespace NoTacticRule

syntax "finish_it" : tactic

/-- error: Tactic `NoTacticRule.tacticFinish_it` has not been implemented -/
#guard_msgs in
theorem n_eq_n (n : Nat) : n = n := by finish_it

end NoTacticRule
