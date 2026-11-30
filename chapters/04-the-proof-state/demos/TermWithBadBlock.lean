-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TermWithBadBlock
Lesson 04-05, read-the-state item 04-05-st. A teammate proves the share check "may view and may
comment" as a term: the first half is a plain term, the second half a tactic block. Lean rejects
the proof. Which part of the term holds the error, which goal was open there, and why does the
line not fit it?
-/
namespace TermWithBadBlock

theorem view_and_comment (member canView verified canComment : Prop)
    (viewRule : member → canView) (commentRule : canView → verified → canComment)
    (hMember : member) (hVerified : verified) : canView ∧ canComment :=
  ⟨viewRule hMember, by
    apply commentRule
    · exact hMember
    · exact hVerified⟩

end TermWithBadBlock
