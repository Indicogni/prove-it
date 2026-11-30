---
id: 04-05-ex2
tier: core
minutes: 8
lesson: 04-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Mixed modes

Term mode and tactic mode nest both ways. This file has one of each on the share service.

1. `view_and_comment` is a term, a pair. Its first half, `viewRule hMember`, is supplied. Its second half opens a tactic block with `by`, and the GAP inside it is yours: prove `canComment` with tactics. Put the cursor inside the GAP first and read the goal the block starts from.
2. `may_share` is a script about a user who was invited to the workspace (`hInvited`, with `inviteRule : invited → member`). It applies the share rule, which leaves one goal per condition, and the first bullet switches back to term mode with `exact show canComment from`. Fill the GAP after `from` with one term of type `canComment`, with no `by`.

The grader checks what each proof proves, not its mode: a script after `from` passes too, so "with no `by`" is a self-check until the engine can grade it. `trivial` is turned off for this item. Each theorem has a witness at the end of the file, as in 04-01-ex1.

This is the code variant. The math variant, 04-05-ex2m, practises the same skill on divisibility; do either.

Repo path: `chapters/04-the-proof-state/exercises/05-ex2-mixed-modes/MixedModes.lean`

Done when: `./prove check 04-05-ex2` prints "goal met: pass".
