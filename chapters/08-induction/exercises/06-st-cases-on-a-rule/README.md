---
id: 08-06-st
tier: read-state
minutes: 6
lesson: 08-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Cases on a rule

The file `RuleCases.lean` has three supplied proofs that each start with `cases h` on a proof of `Ev _`, with a different number inside `Ev`. Each `cases` line carries an anchor, `c1`, `c2` or `c3`. Read the state after each one: in your editor, put the cursor at the end of the `cases h` line, or run

```sh
./prove goals chapters/08-induction/exercises/06-st-cases-on-a-rule/RuleCases.lean
```

Before you look, predict each answer from the rules: which rules can conclude `Ev n`, `Ev (n + 3)` and `Ev 1`? Then write in `ANSWERS.toml`, between the quotes:

1. `goals_c1`: the number of goals after `cases h` in `ev_ne_one` (anchor `c1`).
2. `goals_c2`: the number of goals after `cases h` in `ev_three_more` (anchor `c2`).
3. `hyp_c2`: the type of the proof that `cases` added at `c2` (its name has a dagger, `h✝`; write only the type). Copy the type as the Infoview prints it, spaces included.
4. `goals_c3`: the number of goals after `cases h` in `one_not_ev` (anchor `c3`). Write a number, `0` if there are none.

Then prove `ev_minus_four`: if `n + 4` is even by the rules, so is `n`. Ask which rule built `h`, read what it hands you, and ask again.

Files: `chapters/08-induction/exercises/06-st-cases-on-a-rule/RuleCases.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 08-06-st` prints "goal met: pass".
