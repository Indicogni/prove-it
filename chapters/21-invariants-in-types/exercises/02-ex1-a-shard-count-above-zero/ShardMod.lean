-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShardMod
Warm-up 21-02-ex1. The edge service sends each cache key to one of its shards. You write `shardOf`
so that its shard count can never be zero, then prove that every key lands on a shard that exists.
Nothing here models hashing the key or moving keys when the count changes.
-/
namespace ShardMod

/-- A positive natural number, stored together with a proof that it is not zero. The edge service
uses it for its shard count. -/
abbrev PosNat := {n : Nat // 0 < n}

/-- The shard that stores `key`. A teammate wrote
`def perShard (requests shards : Nat) : Nat := requests % shards`. With `shards = 0` it returns
`requests` itself, a junk answer (lesson 12-03), and every caller must remember to check. Write
`shardOf` so that its count is a `PosNat`: the remainder of `key` divided by the count. -/
-- >>> GAP s1 (warm-up): the remainder of `key` divided by the number inside `shards`.
def shardOf (key : Nat) (shards : PosNat) : Nat :=
  sorry -- GAP
-- <<< GAP s1

/-- Every key lands on a shard that exists, with no hypothesis about the count. -/
theorem shardOf_lt (key : Nat) (shards : PosNat) : shardOf key shards < shards.val := by
  -- >>> GAP g1 (warm-up): the count carries its own proof that it is positive.
  sorry -- GAP
  -- <<< GAP g1

/-- Key 17 with five shards lands on shard 2. -/
theorem kills_17 : shardOf 17 ⟨5, by decide⟩ = 2 := by
  -- >>> GAP g2 (warm-up): both sides compute to the same number.
  sorry -- GAP
  -- <<< GAP g2

/-- Key 4 with seven shards lands on shard 4: a key below the count is its own shard. -/
theorem kills_4 : shardOf 4 ⟨7, by decide⟩ = 4 := by
  -- >>> GAP g3 (warm-up): both sides compute to the same number.
  sorry -- GAP
  -- <<< GAP g3

/-- Key 0 lands on shard 0. -/
theorem kills_0 : shardOf 0 ⟨3, by decide⟩ = 0 := by
  -- >>> GAP g4 (warm-up): both sides compute to the same number.
  sorry -- GAP
  -- <<< GAP g4

/-- Key 100 with seven shards lands on shard 2. -/
theorem kills_100 : shardOf 100 ⟨7, by decide⟩ = 2 := by
  -- >>> GAP g5 (warm-up): both sides compute to the same number.
  sorry -- GAP
  -- <<< GAP g5

/-- Witness: `shardOf_lt` for key 17 and a real count of five shards. -/
theorem shardOf_lt_witness : shardOf 17 ⟨5, by decide⟩ < 5 :=
  shardOf_lt 17 ⟨5, by decide⟩

end ShardMod
