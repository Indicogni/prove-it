---
id: 41-04-st
tier: read-state
minutes: 8
lesson: 41-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read the transparency table

`TripleTable.lean` defines one sum, `n + n + n`, three times: `triple` (an ordinary definition), `tripleR` (marked `@[reducible]`) and `tripleI` (sealed with `@[irreducible]`). In questions 1 to 4 the hypothesis is `h : n + n + n = 6`. For each pair, predict from lesson 41-04 whether the move closes the goal, and write `closes` or `fails` in `ANSWERS.toml`:

1. `exact_ordinary`: `exact h` on the goal `triple n = 6`.
2. `rw_reducible`: `rw [h]` on the goal `tripleR n = 6`.
3. `simp_reducible`: `simp only [h]` on the goal `tripleR n = 6`.
4. `simp_ordinary`: `simp only [h]` on the goal `triple n = 6`.
5. `decide_irreducible`: `decide` on the goal `tripleI 2 = 6`.

You may test a prediction in a scratch file of your own; answer first.

6. `goal_after_unfold`: a teammate started `tripleI_six` with `unfold tripleI` (anchor `u1`). Read the state after that line, in your editor at the end of the line that ends `-- @at u1`, or with

```sh
./prove goals chapters/41-under-the-hood/exercises/04-st-read-the-transparency-table/TripleTable.lean --anchors
```

and write the goal without the turnstile. Then finish the proof in the GAP.

Files: `chapters/41-under-the-hood/exercises/04-st-read-the-transparency-table/TripleTable.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 41-04-st` prints "goal met: pass".
