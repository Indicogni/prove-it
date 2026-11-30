---
id: 04-02-ex2
tier: core
minutes: 8
lesson: 04-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Three checks

Before the share service shows the comment box, it checks three facts: the user may view the document (`canView`), their email address is verified (`verified`), and they are signed in (`signedIn`). The view rule `viewRule : member → canView` says that a member of the document's workspace may view it, and this user is a member (`hMember`).

Both `constructor` lines and every `·` bullet are supplied. Fill the three GAPs, one per goal.

1. Before you write anything, put the cursor at the end of the first `constructor` line and count the goals. `∧` groups to the right, so `canView ∧ verified ∧ signedIn` is `canView ∧ (verified ∧ signedIn)`.
2. GAP `g1`, in the first bullet: prove its goal. No hypothesis has that type; the view rule gives it to you once you hand it the right fact.
3. GAPs `g2` and `g3`, in the bullets nested under the second one: that bullet's goal is itself a conjunction, and the supplied `constructor` splits it. Put the cursor in each nested bullet, read its goal, and close it.

`trivial` is turned off for this item. The theorem `ready_to_comment_witness` at the end of the file applies yours to concrete truth values; `./prove check` proves it once your proof is done.

This is the code variant. The math variant, 04-02-ex2m, practises the same skill on divisibility; do either.

Repo path: `chapters/04-the-proof-state/exercises/02-ex2-three-checks/ThreeChecks.lean`

Done when: `./prove check 04-02-ex2` prints "goal met: pass".
