---
id: 41-03-st
tier: read-state
minutes: 8
lesson: 41-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where choice entered

`EitherWay.lean` holds a teammate's proof, `even_either_way_split`: a batch count `n` is even whether a feature flag is on or off. The flag is any proposition at all. The proof splits on the flag (anchor `r1`) and closes each case (anchors `r2`, `r3`). Its footprint lists `Classical.choice`. Read the states: in your editor, put the cursor at the end of each line that ends `-- @at r1`, `r2` or `r3`; or run

```sh
./prove goals chapters/41-under-the-hood/exercises/03-st-where-choice-entered/EitherWay.lean --anchors
./prove axioms chapters/41-under-the-hood/exercises/03-st-where-choice-entered/EitherWay.lean
```

Before you look, predict each answer from lesson 41-03. Then write in `ANSWERS.toml`, between the quotes:

1. `goals_r1`: after r1, how many goals are open? Write a number.
2. `hf_second`: in the second goal after r1, the type of `hf`, exactly as Lean prints it.
3. `choice_step`: the anchor of the step that brought `Classical.choice` into the footprint.
4. `split_on`: an equation of the form `n % 2 = _`, with a number in place of `_`, that the same proof shape can split on instead. Lean can decide it.

Then prove the locked copy `even_either_way` in the GAP. This item admits only `propext` and `Quot.sound`, so the split of the teammate's proof is refused there.

Files: `chapters/41-under-the-hood/exercises/03-st-where-choice-entered/EitherWay.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 41-03-st` prints "goal met: pass".
