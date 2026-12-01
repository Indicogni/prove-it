---
id: 12-06-st
tier: read-state
minutes: 5
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The summary and the state

A teammate proved that the guarded withdrawal pays and loses nothing: `tryWithdraw_pays` in `chapters/12-honest-statements/demos/PaysAndConserves.lean`. They asked an assistant where the proof stood after its first tactic, and pasted this one-line answer into the pull request:

> After `constructor`, one goal is left: `tryWithdraw bal amt = some (bal - amt)`.

The assistant's sentence is a claim about a proof state. Read the real state after the line `constructor -- @at s1`:

```sh
./prove goals chapters/12-honest-statements/demos/PaysAndConserves.lean
```

In your editor, put the cursor at the end of the `constructor` line. Then answer two questions in `ANSWERS.toml`, each between the quotes:

1. `accurate`: is the assistant's summary accurate? Answer `yes` or `no`.
2. `left_out`: Lean labels each goal with a case name, printed as `case …` above it. Write the case name of the goal the summary leaves out, or write that goal's target, the text after `⊢`, exactly as Lean prints it.

File: `chapters/12-honest-statements/exercises/06-st-the-summary-and-the-state/ANSWERS.toml`

Done when: `./prove check 12-06-st` prints "goal met: every answer matches the protected answers (2 questions)".
