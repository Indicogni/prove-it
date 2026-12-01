---
id: 08-03-st
tier: read-state
minutes: 6
lesson: 08-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# One child forgotten

A teammate's proof that mirroring keeps the number of nodes stops with an error. The attempt is `chapters/08-induction/demos/OneChildForgotten.lean`. Run

```sh
./prove check chapters/08-induction/demos/OneChildForgotten.lean
```

and read the goal Lean left in the `node` case.

1. In `ANSWERS.toml`, under `[unused_hypothesis]`, write the name of the hypothesis of the `node` case that the proof never used: the name only.
2. Under `[leftover_term]`, write the term of the leftover goal that this hypothesis would rewrite, exactly as Lean prints it, spaces included, without outer brackets.
3. In `OneChild.lean`, write the `node` case so that it uses both hypotheses.

The check grades both files together.

Repo paths: `chapters/08-induction/exercises/03-st-one-child-forgotten/OneChild.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 08-03-st` prints "goal met: pass".
