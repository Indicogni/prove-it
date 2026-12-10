---
id: 40-04-st
tier: read-state
minutes: 8
lesson: 40-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What `cases` took away

`WhatCasesTook.lean` holds the start of a proof that `cons a` keeps heterogeneous equality: from `h : p = q` and `hxy : HEq xs ys`, conclude `HEq (Vec.cons a xs) (Vec.cons a ys)`. A teammate wrote two lines, `cases h` (anchor `k1`) and `cases hxy` (anchor `k2`), and stopped. Read the state after each line: in your editor, put the cursor at the end of the line that ends `-- @at k1`, then `-- @at k2`, or run

```sh
./prove goals chapters/40-dependent-types/exercises/04-st-what-cases-took-away/WhatCasesTook.lean --anchors
```

Before you look, predict each answer from lessons 40-03 and 40-04. Then write in `ANSWERS.toml`, between the quotes:

1. `length_gone_k1`: after `cases h`, one of the two length variables is gone. Write its name.
2. `ys_type_k1`: after `cases h`, the type of `ys`. Copy it from the Infoview or from the `goals` output.
3. `batch_gone_k2`: after `cases hxy`, one of the two batches is gone. Write its name.
4. `goal_side_type_k2`: after `cases hxy`, both sides of the goal have one type. Write it. The state does not print it: work it out from the type of `xs` and the type of `Vec.cons`.

Then finish the proof in the GAP.

Files: `chapters/40-dependent-types/exercises/04-st-what-cases-took-away/WhatCasesTook.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 40-04-st` prints "goal met: pass".
