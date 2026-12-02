---
id: 22-02-st
tier: read-state
minutes: 6
lesson: 22-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What wp substitutes

A retry policy counts the attempt, then sets the wait before the next one: double it, or 30 seconds once the count passes 5. `nextDelay_capped` promises that no wait is longer than 30 seconds, as long as the wait so far is at most 15 seconds. The proof in `Backoff.lean` computes the weakest precondition of the two assignments with `simp only [nextDelay, wp]`, and stops there.

Read the state at the end of that line. In the editor, put the cursor at the end of the `simp only` line. In the terminal, run `./prove goals` on the file with that line's number after a colon (`./prove goals <file>` with no number lists every line):

```sh
./prove goals chapters/22-hoare-triples/exercises/02-st-what-wp-substitutes/Backoff.lean
```

1. In `ANSWERS.toml`, next to this README, answer two questions. First: `wp` works backward, from the end of the program to its start, one assignment at a time. Which assignment did it take first, working backward, the one that sets `attempt` or the one that sets `delay`? Write that field's name, and check your answer against the state at the end of the `simp only` line. Second: how many goals are open right after `split` on that state? Write a number in digits.
2. Finish the proof of `nextDelay_capped` in `Backoff.lean`. The statement and the first three lines are locked.

Repo path: `chapters/22-hoare-triples/exercises/02-st-what-wp-substitutes/`

Done when: `./prove check 22-02-st` prints "goal met: pass".
