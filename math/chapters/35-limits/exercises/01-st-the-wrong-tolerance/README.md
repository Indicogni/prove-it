---
id: 35-01-st
tier: read-state
minutes: 6
lesson: 35-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The wrong tolerance

A teammate copied the worked proof that the reciprocal sequence tends to 0, changed one number, and could not finish: the proof ends with `sorry` where `linarith` used to be. The attempt is `math/chapters/35-limits/demos/AboveEpsilon.lean`. Its steps carry anchors `a1` to `a7`. Read the proof state at each one: open the file and put the cursor at the end of each line that ends `-- @at …`. In the terminal, `./prove goals <file>:<line>` prints the state before and after one line. Anchors `a1` to `a4` sit on lines 23 to 26:

```sh
./prove goals math/chapters/35-limits/demos/AboveEpsilon.lean:24
```

Lines 27 to 29 (anchors `a5` to `a7`) hold a nested `by`, and the terminal shows the nested step there; read those three in the Infoview. Line 30, the `sorry`, prints the state after `a7` as its "before":

```sh
./prove goals math/chapters/35-limits/demos/AboveEpsilon.lean:30
```

Compare each state with the same step of `examples/RecipLimit.lean`. Then answer two questions in `ANSWERS.toml`, in this folder, between the quotes:

1. `wrong_step`: the anchor of the step that put the wrong number into the proof, the one line to change so that `linarith` could finish (`a1` to `a7`).
2. `failing_n`: take `ε = 1/2` and `N = 1`. They fit the hypotheses at `a7`: `1/2` is positive and below `1`. The goal at `a7` compares `1 / ε` with `↑n + 1`. Give the index `n ≥ N` for which that goal is false.

File: `math/chapters/35-limits/exercises/01-st-the-wrong-tolerance/ANSWERS.toml`

Done when: `./prove check 35-01-st` prints "goal met".
