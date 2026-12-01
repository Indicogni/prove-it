---
id: 12-05-st
tier: read-state
minutes: 6
lesson: 12-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where the helper enters

`chapters/12-honest-statements/examples/LadderSteps.lean` proves that insertion sort keeps the length of its input, one rewrite per line. Its helper, `orderedInsert_length`, has `sorry` as its proof. The steps of the main theorem carry anchors `r1` to `r6`. Read the proof state at each one: open the file and put the cursor at the end of each line, or run

```sh
./prove goals chapters/12-honest-statements/examples/LadderSteps.lean
```

Answer two questions in `ANSWERS.toml`, in this folder:

1. `helper_step`: give the anchor of the step at which the unproved helper enters the proof of `insertionSort_length`. Look for the step whose goal changes because of the helper's equation.
2. `warns_there`: does Lean print a warning at that step, or anywhere in `insertionSort_length`? Answer `yes` or `no`.

File: `chapters/12-honest-statements/exercises/05-st-where-the-helper-enters/ANSWERS.toml`

Done when: `./prove check 12-05-st` prints "goal met".
