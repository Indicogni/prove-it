---
id: 08-02-st
tier: read-state
minutes: 6
lesson: 08-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What omega saw

A teammate proves `sum_doubleAll`: doubling every element of a list of numbers doubles its sum. They induct on the list. Their `nil` case works. In the `cons` case they call `omega` at once, because the hypothesis `ih` is in the context, and `omega` stops.

Read their attempt, `chapters/08-induction/demos/DoubleAllStuck.lean`, and what `./prove check` prints for it:

```sh
./prove check chapters/08-induction/demos/DoubleAllStuck.lean
```

1. In `ANSWERS.toml` in this folder, under `left_side_atom`, write the letter that stands for the left side of the goal in the `cons` case: the letter only.
2. Under `open_first`, write the name of the definition the proof must open so that the goal mentions `doubleAll rest`, the term inside `ih`: the definition's name only.
3. Prove `sum_doubleAll` in `OmegaSaw.lean`. The induction and the `nil` case are the teammate's, copied; write the `cons` case that works, in GAP `g1`.

Done when: `./prove check 08-02-st` prints "goal met: pass".
