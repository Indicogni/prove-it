---
id: 04-06-ex2
tier: core
minutes: 8
lesson: 04-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The rule that fits

In the share service, two rules let a user view a document: `viewRule : member → canView` (workspace members may view) and `linkRule : linkUser → canView` (so may anyone who arrived through a share link). Invited users become members (`inviteRule : invited → member`), and a viewer with a verified address may comment (`commentRule : canView → verified → canComment`). This user was invited by email (`hInvited`) and has a verified address (`hVerified`). Nothing says the user arrived through a share link.

A teammate's proof that this user may comment fails: `chapters/04-the-proof-state/demos/CommentWrongRule.lean`. Lean underlines one line inside the first bullet.

1. Find the cause, and write it in `chapters/04-the-proof-state/NOTES.md` under 04-06: the step that produced the first goal nothing can prove. Check your note against the hints for this item in `HINTS.md`; the grader checks only the proof in step 2. Open the demo and put the cursor at the end of each tactic line in turn, or print every step with `./prove goals chapters/04-the-proof-state/demos/CommentWrongRule.lean`. Find the first state whose goal nothing in the context can prove, and the step that produced it.
2. Prove the same statement, `may_comment`, in the starter. The lines `apply commentRule` and `· exact hVerified` are supplied; fill the one GAP, the first bullet, which proves `canView`. A correct proof leaves `linkRule` unused, so the editor shows an unused-variable warning on it: that warning is expected here, because `linkRule` is the tempting wrong rule this item is about.

This is the code variant. The math variant, `04-06-ex2m`, practises the same skill on divisibility; do either.

Repo path: `chapters/04-the-proof-state/exercises/06-ex2-the-rule-that-fits/RuleThatFits.lean`

Done when: `./prove check 04-06-ex2` prints "goal met: pass".
