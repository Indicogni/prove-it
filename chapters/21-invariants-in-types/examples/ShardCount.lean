-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShardCount
Lesson 21-02. The edge service splits its response cache into shards and sends each key to one of
them. A shard count of zero would make `key % 0` a junk answer (lesson 12-03). What changes when the
count is a `PosNat`, a number that carries a proof that it is positive? Nothing here models hashing
the key or moving keys when the count changes.
-/
namespace ShardCount

/-- A positive natural number, stored together with a proof that it is not zero. The edge service
uses it for its shard count. -/
abbrev PosNat := {n : Nat // 0 < n}

/-- The shard that stores `key`: the remainder of `key` divided by the shard count. It models the
choice of shard only. -/
def shardOf (key : Nat) (shards : PosNat) : Nat := key % shards.val

/-- Every key lands on a shard that exists. Where does the fact that the count is positive come
from? There is no hypothesis about `shards`. -/
theorem shardOf_lt (key : Nat) (shards : PosNat) : shardOf key shards < shards.val :=
  Nat.mod_lt key shards.property

/-- A cache split into four shards. -/
def fourShards : PosNat := ⟨4, by decide⟩

#eval shardOf 10 fourShards -- @at ten

end ShardCount
