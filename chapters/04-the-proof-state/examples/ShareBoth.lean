-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShareBoth
The share service checks several facts about a user before it lets them act on a document. Each
fact is a bare proposition: `signedIn` (the user is signed in), `verified` (the user's email
address is verified), `member` (the user is a member of the document's workspace). A check that
needs all of them at once is a conjunction. How many goals does each `constructor` leave, and which
goal does each line after it work on? Nothing here is about the code of a real access check.
-/
namespace ShareBoth

/-- Three checks at once. Count the goals after each line before you look. -/
theorem all_three (signedIn verified member : Prop) (hSigned : signedIn) (hVerified : verified)
    (hMember : member) : signedIn ∧ verified ∧ member := by
  constructor -- @at t1 -- @safe
  · exact hSigned -- @at t2 -- @safe
  · constructor -- @at t3 -- @safe
    · exact hVerified -- @at t4 -- @safe
    · exact hMember -- @at t5 -- @safe

/-- Two checks at once: the user is signed in and verified. -/
theorem share_ready (signedIn verified : Prop) (hSigned : signedIn) (hVerified : verified) :
    signedIn ∧ verified := by
  constructor -- @at b1 -- @safe
  · exact hSigned -- @at b2 -- @safe
  · exact hVerified -- @at b3 -- @safe

end ShareBoth
