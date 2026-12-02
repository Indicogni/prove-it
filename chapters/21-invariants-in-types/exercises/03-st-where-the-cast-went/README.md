---
id: 21-03-st
tier: read-state
minutes: 8
lesson: 21-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where the cast went

`WrapStates.lean` holds the ring-buffer cursor `nextSlot` of the edge service and the lesson's theorem about it: if the slot after `cur` is slot 0, then `cur` was the last slot. The proof opens `nextSlot` and splits its `if` (anchors `r1` to `r4`); the end of the second case is left for you. Read the states: in your editor, put the cursor at the end of a line that ends `-- @at r2` or `-- @at r4`, or run

```sh
./prove goals chapters/21-invariants-in-types/exercises/03-st-where-the-cast-went/WrapStates.lean:LINE
```

with `LINE` replaced by the number of that line.

Before you look, predict each answer from lesson 21-03. Then write in `ANSWERS.toml`, between the quotes, exactly as Lean prints it (the arrow is typed `\u`, the mark `✝` is typed `\dag`, `¬` is typed `\not`, and the angle brackets are typed `\<` and `\>`):

1. `print_r2`: after `split at hWrap`, how does Lean print `cur.val`?
2. `true_type_r2`: in the first goal, case `isTrue`, `split` added one hypothesis. Write its type.
3. `false_type_r2`: in the second goal, case `isFalse`, write the type of the hypothesis `split` added there.
4. `wrap_type_r2`: in the second goal, write the type of `hWrap`.
5. `this_type_r4`: after `have := cur.isLt`, write the type of `this`.

Then close the second case in the GAP, from the facts in its context.

Files: `chapters/21-invariants-in-types/exercises/03-st-where-the-cast-went/WrapStates.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 21-03-st` prints "goal met: pass".
