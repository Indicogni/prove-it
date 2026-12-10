---
id: CP1-st2
tier: read-state
minutes: 10
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The witness that falls short

A rate limiter allows `quota w = 4 * w + 1` requests in window `w`. The claim: for any number of
requests `n`, some window allows at least `n`. The claim is true. A teammate's attempt picks a
window, unfolds `quota` and hands the rest to `omega`, which fails.

Read the attempt, `attempt/QuotaReaches.lean`, and the error it produces:

```sh
./prove check checkpoints/CP1-after-07/states/2-the-witness-that-falls-short/attempt/QuotaReaches.lean
./prove goals checkpoints/CP1-after-07/states/2-the-witness-that-falls-short/attempt/QuotaReaches.lean
```

The second command prints the list of steps with their line numbers; add `:` and a line number
to the file name to see the goals before and after that step. `omega` fails because the goal it
is given is false for some `n`, and its message describes the numbers where the goal fails: `a`
and `b` stand for the expressions listed under "where", and `↑n` is `n` turned into an integer
(07-05).

1. In `ANSWERS.toml`, next to this README, answer the three questions it asks:
   - `unprovable_at`: the line number of the tactic after which no tactic could finish the
     proof, as the editor and `./prove goals` number the lines (digits only). The step that
     reports the error and the step that made the goal unprovable can be different steps.
   - `smallest_n`: the smallest `n` for which the goal after that step is false.
   - `window_allows`: for that `n`, the number of requests the window the attempt picks allows.
2. Prove `some_window_allows` in `QuotaFix.lean` with a witness that works for every `n`. The
   statement is locked; the moves are yours. The tactic policy is the CP1 policy: the tactics of
   chapters 00 to 07, as at lesson 07-05.

No hints for this part: the lessons are open, `HINTS.md` is not.

**Checking your work.** Check this task on its own with
`./prove check checkpoints/CP1-after-07/states/2-the-witness-that-falls-short` (or
`./prove check CP1-st2`). It grades `QuotaFix.lean` (no `sorry`, the standard axioms, the
statement and `quota` unchanged and the tactics within the CP1 policy) and compares
`ANSWERS.toml` with the protected answers; a wrong answer names the lesson to revisit. If you
took the fast lane of the Mathematics paths, read 01-00 where it names 01-05. After a
pass, `solutions/checkpoints/CP1-after-07/states/2-the-witness-that-falls-short/EXPLAIN.md`
explains each answer.

Done when: the checkpoint check (`./prove check --checkpoint 1`, or the one-task command above)
prints "goal met" for this task's two files, `QuotaFix.lean` and `ANSWERS.toml`.
