---
id: 45-04-st
tier: read-state
minutes: 6
lesson: 45-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What the plan shows

Lesson 45-04's skeleton exists at three stages, one file each, in `chapters/45-proofs-in-an-ai-world/examples/`: `TopScorePlan.lean` (every proof `sorry`), `TopScoreHalf.lean` and `TopScore.lean`. Read each stage's declaration graph from the repository root:

```sh
./prove deps chapters/45-proofs-in-an-ai-world/examples/TopScorePlan.lean
./prove deps chapters/45-proofs-in-an-ai-world/examples/TopScoreHalf.lean
./prove deps chapters/45-proofs-in-an-ai-world/examples/TopScore.lean
```

Each line gives a declaration, its status (`defined`, `proved`, `sorry` or `blocked`) and the names it uses, in its statement or its proof.

Answer three questions in `ANSWERS.toml`, in this folder, between the quotes. Write a declaration's name as `./prove deps` prints it.

1. `proved_at_stage3`: at the third stage, how many declarations have the status `proved`? Write a number.
2. `plan_main_status`: at the first stage, the status of the main theorem, `best_is_max`, as `./prove deps` prints it.
3. `blocked_if_best_le_open`: at the second stage, suppose the proof of `best_le` were `sorry` too. Which theorem, besides `best_le` itself, would then depend on a `sorry` that it did not before? Write its name, or `none`.

File: `chapters/45-proofs-in-an-ai-world/exercises/04-st-what-the-plan-shows/ANSWERS.toml`

Done when: `./prove check 45-04-st` prints "goal met: every answer matches the protected answers".
