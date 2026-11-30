-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RuleThatFits
Core 04-06-ex2 (code variant), the share service. Two rules conclude `canView`: the member rule and
the share-link rule. This user was invited by email and has a verified address. A teammate's proof
that the user may comment, `demos/CommentWrongRule.lean`, fails one line below its cause. Here you
prove the same statement. The atoms are bare propositions, not facts about a real request.
-/
namespace RuleThatFits

/-- The rules: members may view (`viewRule`), so may users who arrived through a share link
(`linkRule`), invited users become members (`inviteRule`), and viewers with a verified address
may comment (`commentRule`). The facts: this user was invited (`hInvited`) and is verified
(`hVerified`). -/
theorem may_comment (member invited linkUser verified canView canComment : Prop)
    (viewRule : member → canView) (linkRule : linkUser → canView) (inviteRule : invited → member)
    (commentRule : canView → verified → canComment) (hInvited : invited) (hVerified : verified) :
    canComment := by
  apply commentRule
  · -- the first condition of commentRule: canView
    -- >>> GAP g1 (core): prove canView with the rule whose condition this user can reach.
    apply viewRule
    apply inviteRule
    exact hInvited
    -- <<< GAP g1
  · exact hVerified

/-- Witness: `may_comment` at `member := True`, `invited := True`, `linkUser := False`,
`verified := True`, `canView := True`, `canComment := True`; one `decide` per hypothesis, in
order. The user did not arrive through a share link, and every rule still holds. -/
theorem may_comment_witness : True :=
  may_comment True True False True True True (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide)

end RuleThatFits
