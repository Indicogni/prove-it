---
id: 11-04-st
tier: read-state
minutes: 6
lesson: 11-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The plan that does not fit

A teammate wrote a top-down plan for "12 divides the product of four consecutive numbers", `n * (n + 1) * (n + 2) * (n + 3)`: a lemma for the factor 3, a lemma for the factor 4, a lemma that joins them, and an assembly. Every lemma is still `sorry`. They copied the lemma for the factor 4 from the warm-up of this lesson, and now the plan does not check. Read Lean's message, either in the editor or with

```sh
./prove check chapters/11-stuck/demos/TwelvePlan.lean
```

The file is `chapters/11-stuck/demos/TwelvePlan.lean`. Answer two questions in `ANSWERS.toml`, in this folder:

1. `misfit_lemma`: the name of the lemma whose statement does not fit the assembly, as the demo declares it, without backticks.
2. `should_state`: the conclusion that lemma should have, so that the plan checks. Copy it from Lean's message, starting at `4 ∣`, without backticks. The checker ignores extra spaces.

Do not change the demo. Proving the lemmas is not part of this item.

File: `chapters/11-stuck/exercises/04-st-the-plan-that-does-not-fit/ANSWERS.toml`

Done when: `./prove check 11-04-st` prints "goal met".
