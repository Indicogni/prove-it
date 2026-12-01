---
id: 10-05-st
tier: read-state
minutes: 6
lesson: 10-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The atom in the hypothesis

`chapters/10-automation/demos/SumToAtoms.lean` is the `sumTo` proof of lesson 10-05 with one change: its `simp only` line rewrites the goal and leaves the induction hypothesis `ih` alone. `omega` then fails. Read its report:

```sh
./prove check chapters/10-automation/demos/SumToAtoms.lean
```

In your editor, put the cursor at the end of the `simp only` line to see the goal and `ih` that `omega` receives.

1. In `ANSWERS.toml`, under `[goal_atom]`, write the atom from the report's `where` lines that stands for a product in the goal which `ih` never mentions. Write its letter or the product it names.
2. Under `[fix]`, write where `simp only` must also rewrite, so that `ih` and the goal speak the same atoms: the name of the hypothesis, or the whole location clause.

File: `chapters/10-automation/exercises/05-st-the-atom-in-the-hypothesis/ANSWERS.toml`

Done when: `./prove check 10-05-st` prints "goal met: every answer matches the protected answers".
