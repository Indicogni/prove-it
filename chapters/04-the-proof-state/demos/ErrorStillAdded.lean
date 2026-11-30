-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ErrorStillAdded
Lesson 04-06. A theorem whose proof has an error. Is the theorem still added to the file, so that
later lines can mention it? And if it is, what does it rest on?
-/
namespace ErrorStillAdded

/--
error: Type mismatch
  hSigned
has type
  signedIn
but is expected to have type
  verified
-/
#guard_msgs in
theorem verified_user (signedIn verified : Prop) (hSigned : signedIn) : verified := by
  exact hSigned

/-- info: ErrorStillAdded.verified_user (signedIn verified : Prop) (hSigned : signedIn) : verified -/
#guard_msgs in
#check verified_user

/-- info: 'ErrorStillAdded.verified_user' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms verified_user

end ErrorStillAdded
