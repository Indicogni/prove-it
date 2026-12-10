---
id: 43-02-st
tier: read-state
minutes: 6
lesson: 43-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which way it grouped

`chapters/43-macros/demos/GroupingStates.lean` declares the operator `==>` for Boolean implication twice: right-associative in the section `RightAssoc`, left-associative in the section `LeftAssoc`. Each section evaluates the same chain, prints a longer chain with `pp.notation` off, and proves a theorem whose first step unfolds `implies`. Read its outputs and proof states:

```sh
./prove goals chapters/43-macros/demos/GroupingStates.lean --anchors
```

Or open the file in the editor and put the cursor on each `#eval`, each `#check` and the end of each `unfold implies` line in turn.

1. In `ANSWERS.toml`, next to this README, answer the four questions: what `#eval false ==> false ==> false` prints under the left-associative declaration; the term Lean built for `a ==> b && c ==> d` under the right-associative one; what stands inside the parentheses after the first `!` of the goal of `chain_left` once `implies` is unfolded; and under which declaration the chain equals `a && b ==> c`.
2. Prove `groupings_differ` in `WhichWayItGrouped.lean`: the two groupings of `false ==> false ==> false`, written with `implies` by name, are different Booleans.

Repo path: `chapters/43-macros/exercises/02-st-which-way-it-grouped/`

Done when: `./prove check 43-02-st` prints "goal met: pass".
