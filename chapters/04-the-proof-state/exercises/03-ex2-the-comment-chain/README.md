---
id: 04-03-ex2
tier: core
minutes: 8
lesson: 04-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The comment chain

Three rules of the share service form a chain: an invited user is a member (`inviteRule`), a member can view the document (`viewRule`), and a user who can view it and is verified may comment (`commentRule`). Prove that an invited, verified user may comment.

1. The statement `invited → verified → canComment` has two conditions. The line `intro hInvited` is supplied and assumes the first. Inside the GAP, assume the second with `intro`, under a name you choose.
2. The goal is now `canComment`. Work backward: apply the rule that ends in `canComment`. It leaves one goal per condition.

   Applying that rule before the second `intro` also works, with one goal fewer. The goal is then the arrow `verified → canComment`, which matches the last two links of the rule's type, so `apply` leaves only `canView`, and `verified` never needs a name (`chapters/04-the-proof-state/demos/ApplyOnArrowGoal.lean`, lesson 04-03). Both routes pass.
3. Close each goal under its own `·` bullet. One goal needs two more backward steps before a hypothesis fits it.

`trivial` is turned off for this item. The witness at the end of the file applies your theorem to concrete truth values; `./prove check` proves it once your proof is done.

This is the code variant. The math variant, 04-03-ex2m, practises the same skill on divisibility; do either.

Repo path: `chapters/04-the-proof-state/exercises/03-ex2-the-comment-chain/CommentChain.lean`

Done when: `./prove check 04-03-ex2` prints "goal met: pass".
