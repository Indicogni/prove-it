<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 21-02-ex1 · model answer

`shardOf key shards` is `key % shards.val`: the shard count is a `PosNat`, a pair of a number and a proof that it is positive, and `.val` takes the number out. `shardOf_lt` needs `Nat.mod_lt`, which asks for a proof that the divisor is positive; `shards.property` is exactly that proof, so the theorem needs no hypothesis and no caller can pass a count of zero. `kills_17` holds by computation, `17 % 5` is 2, so `rfl` closes it. Compared with the teammate's `perShard`, the junk input `shards = 0` is gone from the type instead of being handled at every call.
