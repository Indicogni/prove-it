-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuotaGuards
Lesson 42-03: a test file is a file of `#guard` lines; building it evaluates each one. Two checks
of `remaining` hold. What does Lean say about a third whose expected value is wrong?
-/
namespace QuotaGuards

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

#guard remaining ⟨2, 5⟩ == 3
#guard remaining ⟨7, 5⟩ == 0

/-- error: Expression
  remaining { used := 2, limit := 5 } == 4
did not evaluate to `true` -/
#guard_msgs in
#guard remaining ⟨2, 5⟩ == 4

end QuotaGuards
