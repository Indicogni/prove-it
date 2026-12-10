---
id: 40-01-st
tier: read-state
minutes: 8
lesson: 40-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The index in each case

`IndexInEachCase.lean` holds a theorem about vectors: mapping a joined vector gives the same vector as joining the mapped parts. A teammate started the proof with `induction xs` (anchor `i1`), without `with` and without names for the cases, and stopped. Read the state after that line: in your editor, put the cursor at the end of the line that ends `-- @at i1`, or run

```sh
./prove goals chapters/40-dependent-types/exercises/01-st-the-index-in-each-case/IndexInEachCase.lean@i1
```

Before you look, predict each answer from lesson 40-01. Then write in `ANSWERS.toml`, between the quotes:

1. `goals_i1`: how many goals there are after `induction xs`.
2. `nil_vector`: in the case `nil`, the vector that stands where `xs` stood, as Lean prints it.
3. `tail_length`: in the case `cons`, the length of the tail, exactly as Lean prints it in the tail's type, mark included.
4. `cons_length`: in the case `cons`, the goal's first vector is `cons` applied to a head and that tail. Its length, from the type of `cons`, in the same notation.

Then finish the proof in the GAP. The hypotheses of the `cons` case have names you cannot type, so name them first: `case cons … =>` (lesson 05-04) gives your names to the most recent hypotheses whose names you cannot type, as many as you write, and leaves the older ones as they are. Read the context again after you name them: how many names did the case need for `ih` to be yours?

Files: `chapters/40-dependent-types/exercises/01-st-the-index-in-each-case/IndexInEachCase.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 40-01-st` prints "goal met: pass".
