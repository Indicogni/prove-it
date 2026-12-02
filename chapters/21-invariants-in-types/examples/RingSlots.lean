-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RingSlots
Lesson 21-03. The edge service keeps the ids of its most recent requests in a ring buffer with
`cap` slots, and spreads keys over `n` shards. Here a slot number and a shard number are values of
`Fin`: each comes with its proof of range. What does `nextSlot` return after the last slot, and if
the next slot is 0, what does that say about the current one? Nothing here models the buffer's
contents or two writers using it at once.
-/
namespace RingSlots

/-- The slot after `cur` in a ring buffer with `cap` slots: one further on, or slot 0 after the
last slot. `hCap` says the buffer has at least one slot, which is what makes slot 0 exist. It
models the cursor only, not the request ids stored in the slots. -/
def nextSlot (cap : Nat) (hCap : 0 < cap) (cur : Fin cap) : Fin cap :=
  if h : cur.val + 1 < cap then ⟨cur.val + 1, h⟩ else ⟨0, hCap⟩

/-- The shard that stores `key` when the cache has `n` shards: the remainder of `key` divided by
`n`, returned with its proof that it is below `n`. It models the choice of shard only, not hashing
or moving keys when `n` changes. -/
def shardOf (n : Nat) (hn : 0 < n) (key : Nat) : Fin n := ⟨key % n, Nat.mod_lt key hn⟩

/-- The cache node that stores `key`, read from the array of node names. The index is a `Fin` of the
array's own size: does the read need any other proof? -/
def nodeFor (nodes : Array String) (hn : 0 < nodes.size) (key : Nat) : String :=
  nodes[shardOf nodes.size hn key]

#eval nodeFor #["cache-a", "cache-b", "cache-c"] (by decide) 7 -- @at node

#eval nextSlot 5 (by decide) ⟨2, by decide⟩ -- @at middle

#eval nextSlot 5 (by decide) ⟨4, by decide⟩ -- @at last

#eval shardOf 8 (by decide) 1234 -- @at shard

/-- If the slot after `cur` is slot 0, then `cur` was the last slot. Which branch of `nextSlot`
can give 0, and what does the other branch know that rules it out? -/
theorem nextSlot_wraps (cap : Nat) (hCap : 0 < cap) (cur : Fin cap)
    (hWrap : (nextSlot cap hCap cur).val = 0) : cur.val + 1 = cap := by
  unfold nextSlot at hWrap -- @at w1
  split at hWrap -- @at w2
  · simp at hWrap -- @at w3
  · have := cur.isLt -- @at w4
    omega -- @at w5

/-- The same theorem, with no `have` in the second case. Where does `omega` find the fact that
`cur` is below `cap` now? -/
theorem nextSlot_wraps' (cap : Nat) (hCap : 0 < cap) (cur : Fin cap)
    (hWrap : (nextSlot cap hCap cur).val = 0) : cur.val + 1 = cap := by
  unfold nextSlot at hWrap
  split at hWrap
  · simp at hWrap
  · omega -- @at v4

end RingSlots
