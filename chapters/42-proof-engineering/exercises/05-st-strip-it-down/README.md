---
id: 42-05-st
tier: read-state
minutes: 6
lesson: 42-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Strip it down

A teammate's claim about a quota fails at `omega`, under a long list of hypotheses. Before you write a minimal working example, decide which hypotheses it must keep. Read the state before the failing step and the message:

```sh
./prove goals chapters/42-proof-engineering/demos/DayEndStuck.lean --anchors
```

Or open `chapters/42-proof-engineering/demos/DayEndStuck.lean` and put the cursor before `omega`.

1. In `ANSWERS.toml`, next to this README, answer three questions: the term in `omega`'s message that hides arithmetic `omega` needed (as the message prints it, without the `↑` in front); how many of the seven hypotheses named `h…` the step needs, at least, once that term is unfolded; and the one hypothesis about the quota's fields that follows from two others.
2. Prove `day_end` in `StripItDown.lean`: make the step see what that term means, then finish.

Answer the questions from the state before you prove. Afterwards, compare with the warnings Lean prints about your proof: once it passes, the check shows unused-variable warnings for the hypotheses your proof never needed. They are expected, and they are not failures; reading them against your answer is part of the task.

Repo path: `chapters/42-proof-engineering/exercises/05-st-strip-it-down/`

Done when: `./prove check 42-05-st` prints "goal met: pass".
