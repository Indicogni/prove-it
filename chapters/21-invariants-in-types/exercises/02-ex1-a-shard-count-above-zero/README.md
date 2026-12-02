---
id: 21-02-ex1
tier: warm-up
minutes: 5
lesson: 21-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A shard count above zero

The edge service sends each cache key to one of its shards. A teammate wrote `perShard (requests shards : Nat) : Nat := requests % shards`. With `shards = 0` it returns `requests` itself, the junk value of lesson 12-03, and every caller has to remember to check. The file supplies `PosNat`, a natural number that carries a proof that it is positive.

1. In GAP `s1`, write the body of `shardOf`: the remainder of `key` divided by the number inside `shards`.
2. In GAP `g1`, prove `shardOf_lt`: every key lands on a shard that exists. The theorem has no hypothesis about the count; the count carries its own proof.
3. In GAPs `g2` to `g5`, prove the four locked evaluations `kills_17`, `kills_4`, `kills_0` and `kills_100`: where keys 17, 4, 0 and 100 land for a given count. Each side computes to the same number.

The file is `chapters/21-invariants-in-types/exercises/02-ex1-a-shard-count-above-zero/ShardMod.lean`.

Done when: `./prove check 21-02-ex1` prints "goal met: pass".
