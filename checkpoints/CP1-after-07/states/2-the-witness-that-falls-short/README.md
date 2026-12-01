---
id: CP1-states-2
tier: read-state
minutes: 8
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The witness that falls short

A rate limiter allows `quota w = 4 * w + 1` requests in window `w`. The claim: for any number of
requests `n`, some window allows at least `n`. The claim is true. A teammate's attempt picks a
window, unfolds `quota` and hands the rest to `omega`, which fails.

Read the attempt, `QuotaReaches.lean` in this folder, and the error it produces:

```sh
./prove check checkpoints/CP1-after-07/states/2-the-witness-that-falls-short/QuotaReaches.lean
./prove goals checkpoints/CP1-after-07/states/2-the-witness-that-falls-short/QuotaReaches.lean:<line>
```

`omega` fails because the goal it is given is false for some `n`, and its message describes the
numbers where the goal fails: `a` and `b` stand for the expressions listed under "where", and
`↑n` is `n` turned into an integer (07-05).

Answer in your own notes, before you look anything up:

1. After which step could no tactic finish the proof? Name the step by its text. The step that
   reports the error and the step that made the goal unprovable can be different steps.
2. Why? Give the smallest `n` for which the goal after that step is false, and compute both sides
   for it.
3. Which witness works for every `n`? Say why in one sentence, without running anything.

Write your answers before you compare them with
`solutions/checkpoints/CP1-after-07/states/ANSWERS.md`.
