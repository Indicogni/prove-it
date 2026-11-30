-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NestedByEndsEarly
Read-the-state item 04-06-st, the share service. A teammate proves "the user may comment and is
signed in" as a pair. The first half is a tactic block inside the term, and it stops one step
short. Where does Lean report the problem, and where does the missing step belong?
-/
namespace NestedByEndsEarly

theorem comment_and_signed (member canView verified canComment signedIn : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment)
    (hMember : member) (hVerified : verified) (hSigned : signedIn) : canComment ∧ signedIn :=
  ⟨by
    apply commentRule -- @at n1
    exact viewRule hMember, hSigned⟩ -- @at n2

end NestedByEndsEarly
