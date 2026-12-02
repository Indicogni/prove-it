---
id: 21-01-st
tier: read-state
minutes: 8
lesson: 21-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The fact `split` names

`SplitNames.lean` holds the status read of the edge service, `statusOr`, and a proof of `statusOr_full`: a line with at least three fields gets its field at index 2. The proof unfolds `statusOr` and splits its `if` (anchors `r1` to `r3`); the second case is left for you. Read the state after `split`: in your editor, put the cursor at the end of the line that ends `-- @at r2`, or run

```sh
./prove goals chapters/21-invariants-in-types/exercises/01-st-the-fact-split-names/SplitNames.lean:LINE
```

with `LINE` replaced by the number of that line.

Before you look, predict each answer from lesson 21-01. Then write in `ANSWERS.toml`, between the quotes:

1. `name_r2`: in the first goal, case `isTrue`, `split` added one hypothesis. Write its name exactly as Lean prints it. The mark after the letter is typed `\dag`.
2. `false_type_r2`: in the second goal, case `isFalse`, write the type of that hypothesis.
3. `clash_r2`: in the `isFalse` goal, the new hypothesis cannot hold together with one of the others. Write that other hypothesis's name.

Then close the `isFalse` case in the GAP. Name the hypothesis first, with `next h =>` (lesson 05-04) or `rename_i h` (lesson 11-06), so that you can write it in a term, and use it: a proof of `2 < fields.size` together with `h` gives anything, by `absurd` (lesson 05-03). The supplied `has_index_two hs` is such a proof.

`omega`, `grind`, `simp`, `simp_all`, `contradiction`, `assumption` and `trivial` are refused in this exercise. Each of them searches the context and would close the case without the name, and naming an inaccessible hypothesis is the move you need when the tactic that closes a case cannot search the context for you.

Files: `chapters/21-invariants-in-types/exercises/01-st-the-fact-split-names/SplitNames.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 21-01-st` prints "goal met: pass".
