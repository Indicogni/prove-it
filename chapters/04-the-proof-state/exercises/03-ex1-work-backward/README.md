---
id: 04-03-ex1
tier: warm-up
minutes: 5
lesson: 04-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Work backward

The file starts with a worked proof, `view_of_invite`: an invited user can view the document. It assumes the condition with `intro`, then works backward from the goal with `apply`, one rule at a time, and closes the last goal with `exact`.

1. Open the file and put the cursor at the end of each line of `view_of_invite` in turn. Watch the goal in the Infoview change after each line.
2. Prove `comment_of_view`: a verified user who can view the document may comment. Fill the one GAP. The goal is an implication, so start by assuming its condition. Then work backward from `canComment` with the comment rule. It asks for two things, so you get two goals; close each one with a hypothesis.

`trivial` is turned off for this item. The grader checks that your proof proves the statement; a one-line term would pass too, so `intro` and `apply` are the practice you set yourself. Each theorem has a witness at the end of the file: the theorem applied to concrete truth values, which `./prove check` proves once your proof is done.

Repo path: `chapters/04-the-proof-state/exercises/03-ex1-work-backward/WorkBackward.lean`

Done when: `./prove check 04-03-ex1` prints "goal met: pass".
