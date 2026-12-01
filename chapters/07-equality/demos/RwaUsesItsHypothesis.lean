-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RwaUsesItsHypothesis
`rwa [h] at h1` rewrites the hypothesis `h1` with `h`, then tries to close the goal. Here the goal
is `b = 7`, and the context holds `h2 : b = 7`, which is exactly the goal. After the rewrite,
`h1` says `b + 1 = 5`. Which hypothesis does `rwa` close the goal with?
-/
namespace RwaUsesItsHypothesis

/--
error: Type mismatch: The rewritten hypothesis
  h1
has type
  b + 1 = 5
but is expected to have type
  b = 7
-/
#guard_msgs in
example (a b : Nat) (h : a = b) (h1 : a + 1 = 5) (h2 : b = 7) : b = 7 := by
  rwa [h] at h1

/-! When the rewritten hypothesis is the goal, `rwa` closes it. -/

example (a b : Nat) (h : a = b) (h1 : a + 1 = 5) : b + 1 = 5 := by
  rwa [h] at h1

end RwaUsesItsHypothesis
