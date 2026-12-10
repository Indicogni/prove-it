---
id: 45-03-st
tier: read-state
minutes: 5
lesson: 45-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where the proof leaves the board

`chapters/45-proofs-in-an-ai-world/examples/FlaggedSteps.lean` holds the agent's theorem from AI item 45-ai3, `above_cap_eq_zero`, with its proof written out in four steps, anchored `f1` to `f4`. Print the proof state before and after each step:

```sh
./prove goals chapters/45-proofs-in-an-ai-world/examples/FlaggedSteps.lean --anchors
```

Or put the cursor at the end of each step's line in your editor. Then answer three questions in `ANSWERS.toml`, each between the quotes:

1. `target_before_f1`: the target before the step anchored `f1`, the text after `⊢`, exactly as Lean prints it.
2. `target_after_f1`: the target after the step anchored `f1`, written the same way. Compare it with your first answer: what does the proof still have to say about the board?
3. `added_at_f2`: the step anchored `f2` adds one hypothesis, `h`. Copy its type, the text after `h :`, exactly as Lean prints it.

File: `chapters/45-proofs-in-an-ai-world/exercises/03-st-which-step-uses-the-clash/ANSWERS.toml`

Done when: `./prove check 45-03-st` prints "goal met: every answer matches the protected answers (3 questions)".
