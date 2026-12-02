---
id: 21-05-st
tier: read-state
minutes: 8
lesson: 21-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two pools, one named `pool`

`NamedPool.lean` holds the edge service's database pool with its capacity in its type, and a proof a teammate started: with a capacity of 3, at most 3 connections are in use. The first line is `rw [h] at pool` (anchor `r1`), and then the teammate stopped. Read the state after that line: in your editor, put the cursor at the end of the line that ends `-- @at r1`, or run

```sh
./prove goals chapters/21-invariants-in-types/exercises/05-st-two-pools-named-pool/NamedPool.lean:LINE
```

with `LINE` replaced by the number of that line.

Before you look, predict each answer from lesson 21-05. Then write in `ANSWERS.toml`, between the quotes:

1. `goal_pool_r1`: the goal mentions one pool. Write its name exactly as Lean prints it. Copy it from the Infoview or from the `goals` output, mark included.
2. `new_pool_type_r1`: the type of the hypothesis named `pool`.
3. `old_pool_type_r1`: the type of the pool the goal mentions.
4. `namer`: a tactic that gives that pool a name you can type (the tactic only, no arguments).

Then finish the proof in the GAP, with the proof `fits` of the pool the goal mentions. You cannot type its name as shown, so either give it a name first, or run `subst h` (lesson 21-02) first and read the context again before you write the last line: which pools are there now, and which one can you name?

Files: `chapters/21-invariants-in-types/exercises/05-st-two-pools-named-pool/NamedPool.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 21-05-st` prints "goal met: pass".
