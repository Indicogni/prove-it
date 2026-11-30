---
id: 04-02-ex1
tier: warm-up
minutes: 5
lesson: 04-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Split the check

The share service checks two facts about a user at once, so the statement is a conjunction.

1. Read the worked proof at the top of the file, an `example` (a proof without a name). Put the cursor at the end of each line and watch the goal stack in the Infoview: `constructor` leaves one goal per part, and each `·` block closes one of them.
2. Finish `member_and_verified`: the user is verified and is a member of the workspace. The `constructor` line and the two bullets are supplied; fill GAP g1 in the first bullet and GAP g2 in the second. Put the cursor inside each bullet first and read its goal. The hypotheses come with `hMember` first, but the goal starts with `verified`: the first goal after `constructor` is the left part of the goal, whatever order the hypotheses are in.

`trivial` is turned off for this item, so that one word does not close both parts at once. The theorem `member_and_verified_witness` at the end of the file applies yours to concrete truth values, as in 04-01-ex1; `./prove check` proves it once your proof is done.

Repo path: `chapters/04-the-proof-state/exercises/02-ex1-split-the-check/SplitTheCheck.lean`

Done when: `./prove check 04-02-ex1` prints "goal met: pass".
