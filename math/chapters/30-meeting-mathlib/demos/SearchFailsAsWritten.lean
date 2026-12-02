-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SearchFailsAsWritten
Lesson 30-03: the two-squares inequality written three more ways. Each statement is true, and the
same Mathlib lemma is behind all three. Does `exact?` close any of them as written? And what does
`exact` say when it is handed the lemma unchanged? And what does a search that runs out of time
say, for comparison?
-/
namespace SearchFailsAsWritten

-- A search that runs out of time says so. The heartbeat limit here is set very low on purpose,
-- and this search comes first in the file, before any other search has run.
/--
error: (deterministic) timeout at `whnf`, maximum number of heartbeats (2000) has been reached

Note: Use `set_option maxHeartbeats <num>` to set the limit.

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
set_option maxHeartbeats 2000 in
example (a b : ℝ) : a * b * 2 ≤ a ^ 2 + b ^ 2 := by
  exact?

/-- error: `exact?` could not close the goal. Try `apply?` to see partial suggestions. -/
#guard_msgs in
example (a b : ℝ) : 2 * a * b ≤ b ^ 2 + a ^ 2 := by
  exact?

/-- error: `exact?` could not close the goal. Try `apply?` to see partial suggestions. -/
#guard_msgs in
example (a b : ℝ) : a * (2 * b) ≤ a ^ 2 + b ^ 2 := by
  exact?

/-- error: `exact?` could not close the goal. Try `apply?` to see partial suggestions. -/
#guard_msgs in
example (a b : ℝ) : 2 * (a * b) ≤ a ^ 2 + b ^ 2 := by
  exact?

/--
error: Type mismatch
  two_mul_le_add_sq a b
has type
  2 * a * b ≤ a ^ 2 + b ^ 2
but is expected to have type
  2 * a * b ≤ b ^ 2 + a ^ 2
-/
#guard_msgs in
example (a b : ℝ) : 2 * a * b ≤ b ^ 2 + a ^ 2 := by
  exact two_mul_le_add_sq a b

end SearchFailsAsWritten
