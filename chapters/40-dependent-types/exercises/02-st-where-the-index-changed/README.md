---
id: 40-02-st
tier: read-state
minutes: 8
lesson: 40-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where the index changed

`AppendSlot.lean` joins two batches of readings with `append` (lesson 40-01) and claims that a slot of the first batch reads the same value after the second batch is appended. The slot of the joined batch is written `⟨i.val, by omega⟩`: the same number as `i`, with a proof that it is below the joined length. The proof starts with `induction xs` and, in the `cons` case, `rcases i with ⟨_ | k, h⟩` (anchor `r2`). Read the states: in your editor, put the cursor at the end of the line that ends `-- @at r1`, then of the line that ends `-- @at r2`, or run

```sh
./prove goals chapters/40-dependent-types/exercises/02-st-where-the-index-changed/AppendSlot.lean --anchors
```

Before you look, predict each answer from lesson 40-02. Then write in `ANSWERS.toml`, between the quotes:

1. `slot_type_r1`: in the `nil` case (anchor `r1`), the type of `i`.
2. `slot_type_r2`: in the `cons` case, before the split, the type of `i`. Copy any inaccessible name with its mark.
3. `bound_succ_r2`: after the split, in the second goal, the type of `h`.
4. `goals_r2`: the number of goals after the split.

Then finish the two `next` blocks, one per case of the slot. The theorem's own hypothesis `ih` is about the slots of the shorter batch: which slot of it does the second case need, and which fact proves that slot is in range?

Files: `chapters/40-dependent-types/exercises/02-st-where-the-index-changed/AppendSlot.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 40-02-st` prints "goal met: pass".
