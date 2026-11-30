-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShowChecksTheGoal
Lesson 04-04. `show` writes the goal you believe you have. When your belief matches Lean's goal,
nothing changes except that the reader can see it; when it does not, `show` stops the proof. The
failing case is pinned below with `#guard_msgs`.
-/
namespace ShowChecksTheGoal

theorem share_ready (signedIn verified : Prop) (hSigned : signedIn) (hVerified : verified) :
    signedIn ∧ verified := by
  show signedIn ∧ verified
  constructor
  · exact hSigned
  · exact hVerified

/--
error: `show` tactic failed, pattern
  verified ∧ signedIn
is not definitionally equal to target
  signedIn ∧ verified
-/
#guard_msgs in
theorem share_ready_misread (signedIn verified : Prop) (hSigned : signedIn) (hVerified : verified) :
    signedIn ∧ verified := by
  show verified ∧ signedIn
  constructor
  · exact hVerified
  · exact hSigned

end ShowChecksTheGoal
