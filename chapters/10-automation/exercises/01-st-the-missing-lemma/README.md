---
id: 10-01-st
tier: read-state
minutes: 6
lesson: 10-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The missing lemma

Read what `simp only` left, and where `simp` stopped. The goals differ from the ones the lesson reads: the empty list is in front this time. Write each answer in `ANSWERS.toml`, between the quotes.

1. Run `./prove check chapters/10-automation/demos/SimpOnlyFront.lean` and read the goal left after `simp only [List.length_append]`. Which library lemma would rewrite the piece that is left? Write its full name (`missing_lemma`).
2. Run `./prove check chapters/10-automation/demos/SimpOnlyFrontNil.lean`. That lemma is now in the list, and a goal is still left. Which lemma from lesson 07-02 rewrites what is left? Write its full name (`still_left`).
3. Open `chapters/10-automation/examples/RetryLog.lean` and step through `double_add` in the Infoview, or in the lab. On which line does `simp` stop at its normal form and leave a goal for the next tactic? Write the marker after `-- @at` on that line, as it appears in the file (`normal_form`).

Repo path: `chapters/10-automation/exercises/01-st-the-missing-lemma/ANSWERS.toml`

Done when: `./prove check 10-01-st` prints "goal met: every answer matches the protected answers".
