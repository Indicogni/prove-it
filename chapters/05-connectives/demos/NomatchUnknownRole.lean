-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NomatchUnknownRole
Lesson 05-04's second error. `nomatch` closes a goal from an equation between two different
constructors, `false = true`, as it does from a proof of `False` (05-03). It cannot do so while
the equation still mentions an unknown role `r`: `canPublish r` does not compute, so Lean cannot
see that the two sides differ, and it reports the case it could not rule out as "Missing cases".
The fix splits on `r` first: `cases r <;> exact nomatch h`. The sidecar expects the missing case.
-/
namespace NomatchUnknownRole

/-- The roles of the share policy. -/
inductive Role where
  | owner
  | editor
  | viewer

/-- Publishing is switched off for every role while the service is frozen. -/
def canPublish : Role → Bool
  | Role.owner => false
  | Role.editor => false
  | Role.viewer => false

/-- An equation between two different constructors has no proof, so `nomatch` closes the goal. -/
theorem from_false_eq_true (h : false = true) : 1 = 2 := by
  exact nomatch h

/-- With `r` unknown, `canPublish r = true` is not yet an equation between constructors. -/
theorem nobody_publishes (r : Role) (h : canPublish r = true) : False := by
  exact nomatch h

end NomatchUnknownRole
