---
id: CP3M-st1
tier: read-state
minutes: 12
lesson: 31-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# States task 1: the cast in the mean

A team scored `total` points in `count` games, both natural numbers. A teammate defined the average per game as a real number, `mean total count`, so that 7 points in 2 games average 3.5 and not 3. Their claim: if the team played at least one game (`hc : 0 < count`) and scored at least as many points as games (`h : count ≤ total`), the average is at least 1. The claim is true. Their proof ends in `linarith`, and `linarith` fails.

Read the attempt, `attempt/MeanAttempt.lean`, one step at a time:

```sh
./prove goals math/checkpoints/CP3M-after-33/states/1-the-cast-in-the-mean/attempt/MeanAttempt.lean
```

That prints the list of steps. To see the hypotheses and the goal before and after one step, add `:` and its line number to the path, for example `…/MeanAttempt.lean:22` for the `rw`. In the editor, put the cursor at the end of each tactic line in turn instead. Watch two things: the type of the numbers in the goal, and which hypotheses are about which type.

1. In `ANSWERS.toml`, next to this README, answer the three questions it asks:
   - `cast_at`: the line number of the tactic after which the goal first shows the cast arrow `↑` (read "cast"), as the editor and `./prove goals` number the lines (digits only).
   - `unread`: the hypothesis that `linarith` needed and could not use. Write its name.
   - `why`: why `linarith` failed. Write one letter from the list below.
2. Prove `one_le_mean` in `MeanFix.lean`. The statement is locked; the moves are yours. You may name library lemmas you find (`exact?` and `#check` are fine while you work), and the tactic policy is the CP3-M policy: the tactics introduced by chapter 33 on every path that includes CP3-M (so `simpa`, from lesson 30-05, but not `grind`).

The reasons for `why`:

- A: `h` is a fact about natural numbers. In the goal, `↑count` and `↑total` are real numbers, and `linarith` treats each of them as an unknown of its own, with no link to `count` and `total`; so `h` tells it nothing about them.
- B: the claim is false over the real numbers: when `count` is 0, the average is 0, which is less than 1.
- C: `linarith` cannot work with the product `1 * ↑count` that the `rw` left: a product is not linear.

No hints for this part: the lessons are open, `HINTS.md` is not.

**Checking your work.** Check this task on its own with `./prove check math/checkpoints/CP3M-after-33/states/1-the-cast-in-the-mean` (or `./prove check CP3M-st1`). It grades `MeanFix.lean` (no `sorry`, the standard axioms, the statement unchanged, every hypothesis used, a hidden witness that applies your result to a team with 10 points in 4 games, and the CP3-M tactic policy) and compares `ANSWERS.toml` with the protected answers. After a pass, `math/solutions/checkpoints/CP3M-after-33/states/1-the-cast-in-the-mean/EXPLAIN.md` explains each answer and names the lessons to revisit.

Done when: the checkpoint check (`./prove check --checkpoint 3M`, or the one-task command above) prints "goal met" for this task's two files, `MeanFix.lean` and `ANSWERS.toml`.
