---
id: 21-04-ex2
tier: core
minutes: 10
lesson: 21-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A pool never empty

The edge service keeps its backends in a `NonEmptyList`: a first backend `head`, then a list `tail` of the others, so an empty pool cannot be written down. When a second data centre comes online, its pool is merged into the first, and the result must again be a pool that cannot be empty.

1. In GAP `s1`, write `NonEmptyList.append xs ys`: the backends of `xs`, then those of `ys`, in order.
2. Prove `append_two_pools` and `append_one_pool`: two merges written out. When your definition is right, both sides compute to the same pool.
3. Prove `toList_append`: listing the merged pool gives the two lists joined.
4. Prove `length_append`, then `toList_length_pos`: every pool lists at least one backend, the shape as a lemma, like `length_pos` in lesson 21-04.
5. Prove `length_lt_append`: merging always adds at least one backend. It holds because `ys` cannot be empty, and `omega` needs that fact handed over: it reads `ys.toList.length` as an unknown number, which might be 0. Bring `toList_length_pos ys` in with `have`. In this theorem the proof must use `toList_length_pos`, and `simp`, `simp_all`, `simpa`, `grind` and `decide` are refused: unfolding the definitions would rebuild the shape fact instead of using it. Before you start, ask yourself whether the same statement would hold for two plain lists.

File: `chapters/21-invariants-in-types/exercises/04-ex2-a-pool-never-empty/PoolNeverEmpty.lean`

Done when: `./prove check 21-04-ex2` prints "goal met: pass".
