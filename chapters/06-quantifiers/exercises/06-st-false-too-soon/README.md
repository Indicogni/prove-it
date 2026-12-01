---
id: 06-06-st
tier: read-state
minutes: 8
lesson: 06-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# False too soon

`P` is any property of natural numbers, and `h : ¬ ∀ n, P n` says that not every number has it. Then some number lacks it: `∃ n, ¬ P n`. A teammate's proof switches the goal to `False` with `exfalso`, uses `h`, and gets stuck.

Read the attempt, `chapters/06-quantifiers/demos/ExfalsoOnNotForall.lean`. Step through it in the editor (put the cursor at the end of each tactic line), or print every step and its goals with:

```sh
./prove goals chapters/06-quantifiers/demos/ExfalsoOnNotForall.lean
```

1. In `chapters/06-quantifiers/NOTES.md` (written by `./prove notes 06`), under 06-06, write the step after which no tactic could finish the proof, and why. Hint for the why: find one property `P` for which `h` is true. If `h` can be true, can `False` follow from it?
2. Prove `some_lacks` in the starter: fill the one GAP, without `exfalso`, which throws the goal away. If you switch to `False`, keep the negated goal as a hypothesis, as proof by contradiction does (`Classical.byContradiction`, lesson 05-06). Two routes work. One is a law from lesson 06-06. The other is proof by contradiction, used twice: once for the whole goal, and once for a single number.

The witness at the end of the file applies `some_lacks` to the property "below 5".

Repo path: `chapters/06-quantifiers/exercises/06-st-false-too-soon/SomeLacks.lean`

Done when: `./prove check 06-06-st` prints "goal met: pass".
