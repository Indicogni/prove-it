---
id: 21-02-st
tier: read-state
minutes: 8
lesson: 21-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What subst removed

`SubstSteps.lean` holds the port parser of the edge service and a proof of `parse_of_val`: if `n` is the number of the port `p`, parsing `n` gives `p` back. It is lesson 21-02's lab read the other way. The proof starts with `subst h`, unfolds the parser and splits its check (anchors `q1` to `q4`); the second case is left for you. Read the states: in your editor, put the cursor at the end of each line that ends `-- @at …`, or run

```sh
./prove goals chapters/21-invariants-in-types/exercises/02-st-what-subst-removed/SubstSteps.lean
```

Before you look, predict each answer from lesson 21-02. Then write in `ANSWERS.toml`, between the quotes:

1. `gone_q1`: after `subst h` (anchor `q1`), one of the variables `n` and `p` no longer appears. Which one? In the lab it was the other kind of variable.
2. `goal_q1`: the goal after `subst h`, the text after the turnstile, exactly as Lean prints it.
3. `false_type_q3`: after `split` (anchor `q3`), in the second goal, case `isFalse`, the type of the hypothesis that `split` added.

Then close the `isFalse` case in the GAP. Its new hypothesis has an inaccessible name (`h✝`), so name it first, with `next h =>` (lesson 05-04) or `rename_i h` (lesson 11-06). The case cannot happen: `p` carries a proof of the opposite, and a proof together with its negation gives anything, by `absurd` (lesson 05-03). `omega`, `grind`, `simp_all`, `contradiction`, `assumption` and `trivial` are refused in this exercise: each searches the context and would close the case without the name.

Files: `chapters/21-invariants-in-types/exercises/02-st-what-subst-removed/SubstSteps.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 21-02-st` prints "goal met: pass".
