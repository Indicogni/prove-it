---
id: CP2-st2
tier: read-state
minutes: 10
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# States task 2: the witness picked too soon

Every natural number leaves remainder 0, 1 or 2 when you divide it by 3. Written without `%`, as three equations: for every `n` there is a `k` with `n = 3 * k`, or `n = 3 * k + 1`, or `n = 3 * k + 2`. A teammate proved it by induction on `n`. The base case closes. In the step case, `omega` fails on the last line, and the teammate concluded that `omega` "is not strong enough for existentials".

Read the attempt, `attempt/ThreeAttempt.lean`, one step at a time:

```sh
./prove goals checkpoints/CP2-after-12/states/2-the-witness-picked-too-soon/attempt/ThreeAttempt.lean
```

Add `:` and a line number to see the hypotheses and the goal before and after one step. For each step of the `succ` case, ask: is the goal still true in every case that the hypotheses allow? A goal can become false before the tactic that reports it.

1. In `ANSWERS.toml`, next to this README, answer the three questions it asks:
   - `unprovable_at`: the line number of the tactic after which the goal could no longer be proved, as the editor and `./prove goals` number the lines (digits only).
   - `bad_remainder`: for which remainder of `m` on division by 3 is that goal false? Write `0`, `1` or `2`.
   - `witness`: in that case, the witness that works for `m + 1` is `k` plus a number. Write that number.
2. Prove `three_cases` in `ThreeFix.lean`. The statement is locked; the moves are yours, except that `/` and `%` are refused in this proof: the point is to choose a witness in each case, not to compute one. The tactic policy is the CP2 policy: every tactic of chapters 00 to 12 on your path.

No hints for this part: the lessons are open, `HINTS.md` is not.

**Checking your work.** Check this task on its own with `./prove check checkpoints/CP2-after-12/states/2-the-witness-picked-too-soon` (or `./prove check CP2-st2`). It grades `ThreeFix.lean` (no `sorry`, the standard axioms, the statement unchanged, that `/` and `%` are absent and the tactics within the CP2 policy) and compares `ANSWERS.toml` with the protected answers. After a pass, `solutions/checkpoints/CP2-after-12/states/2-the-witness-picked-too-soon/EXPLAIN.md` explains each answer and names the lessons to revisit.

Done when: the checkpoint check (`./prove check --checkpoint 2`, or the one-task command above) prints "goal met" for this task's two files, `ThreeFix.lean` and `ANSWERS.toml`.
