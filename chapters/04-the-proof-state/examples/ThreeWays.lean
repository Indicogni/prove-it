-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ThreeWays
The share check proved three ways: a user who is signed in (`signedIn`) and whose email address is
verified (`verified`) is both. First a tactic script, then a term with no tactic at all, then a
term with one tactic block inside it. The three proofs read differently. Do they build different
proofs? The `#print` blocks at the end of the file answer.
-/
namespace ThreeWays

/-- The share check as a tactic script: split the goal, then close each half. -/
theorem share_ready (signedIn verified : Prop) (hSigned : signedIn) (hVerified : verified) :
    signedIn ∧ verified := by
  constructor -- @at s1 -- @safe
  · exact hSigned -- @at s2 -- @safe
  · exact hVerified -- @at s3 -- @safe

/-- The share check as a term: no `by`, so no tactic runs. -/
theorem share_ready_term (signedIn verified : Prop) (hSigned : signedIn)
    (hVerified : verified) : signedIn ∧ verified :=
  ⟨hSigned, hVerified⟩

/-- The share check as a mix: a term whose second half is a tactic block. -/
theorem share_ready_mixed (signedIn verified : Prop) (hSigned : signedIn)
    (hVerified : verified) : signedIn ∧ verified :=
  ⟨hSigned, by exact hVerified⟩ -- @at m1 -- @safe

-- The editor prints each statement on one line. The checks below ignore how the output is split
-- into lines (`whitespace := lax`), so they hold at the editor's width and at `./prove`'s.
/--
info: theorem ThreeWays.share_ready : ∀ (signedIn verified : Prop),
  signedIn → verified → signedIn ∧ verified :=
fun signedIn verified hSigned hVerified => ⟨hSigned, hVerified⟩
-/
#guard_msgs (whitespace := lax) in
#print share_ready

/--
info: theorem ThreeWays.share_ready_term : ∀ (signedIn verified : Prop),
  signedIn → verified → signedIn ∧ verified :=
fun signedIn verified hSigned hVerified => ⟨hSigned, hVerified⟩
-/
#guard_msgs (whitespace := lax) in
#print share_ready_term

/--
info: theorem ThreeWays.share_ready_mixed : ∀ (signedIn verified : Prop),
  signedIn → verified → signedIn ∧ verified :=
fun signedIn verified hSigned hVerified => ⟨hSigned, hVerified⟩
-/
#guard_msgs (whitespace := lax) in
#print share_ready_mixed

end ThreeWays
