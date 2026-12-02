-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RingAndShard
Core 21-03-ex2. Four facts about the edge service: the ring buffer's cursor wraps to slot 0 after
the last slot, two keys with the same remainder land on the same shard, lengths that a monitoring
API reports as signed integers stay below the capacity as natural numbers too, and a bound on
reported frame sizes holds with the cast moved onto the parts. Nothing here models the buffer's
contents, hashing keys, or the monitoring API itself.
-/
namespace RingAndShard

/-- The slot after `cur` in a ring buffer with `cap` slots: one further on, or slot 0 after the
last slot. It models the cursor only, not the request ids stored in the slots. -/
def nextSlot (cap : Nat) (hCap : 0 < cap) (cur : Fin cap) : Fin cap :=
  if h : cur.val + 1 < cap then ⟨cur.val + 1, h⟩ else ⟨0, hCap⟩

/-- The shard that stores `key` when the cache has `n` shards, with its proof that it is below
`n`. It models the choice of shard only. -/
def shardOf (n : Nat) (hn : 0 < n) (key : Nat) : Fin n := ⟨key % n, Nat.mod_lt key hn⟩

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- After the last slot, the cursor goes back to slot 0. -/
theorem nextSlot_last (cap : Nat) (hCap : 0 < cap) (cur : Fin cap) (hLast : cur.val + 1 = cap) :
    nextSlot cap hCap cur = ⟨0, hCap⟩ := by
  -- >>> GAP g1 (core): open `nextSlot`, split its `if`, and rule out the branch that cannot happen.
  unfold nextSlot
  split
  · omega
  · rfl
  -- <<< GAP g1

/-- Two keys with the same remainder land on the same shard. -/
theorem same_shard (n : Nat) (hn : 0 < n) (a b : Nat) (h : a % n = b % n) :
    shardOf n hn a = shardOf n hn b := by
  -- >>> GAP g2 (core): two `Fin` values are equal when their numbers are.
  exact Fin.ext h
  -- <<< GAP g2

/-- The monitoring API reports each length as a signed integer; if every reported length is at
most the capacity, every length is, as a natural number. -/
theorem reported_le (lengths : List Nat) (cap : Nat)
    (h : ∀ x ∈ lengths, (x : Int) ≤ (cap : Int)) : ∀ x ∈ lengths, x ≤ cap := by
  -- >>> GAP g3 (core): `h` and the goal differ only by casts, under a `∀`.
  exact_mod_cast h
  -- <<< GAP g3

/-- The monitoring API reports each frame, a payload of length `x` plus a `header`, as a signed
integer cast from the frame's size. If every reported frame fits the capacity, then so does every
payload plus header, with the casts on the parts. -/
theorem reported_frames (lengths : List Nat) (header cap : Nat)
    (h : ∀ x ∈ lengths, ((x + header : Nat) : Int) ≤ (cap : Int)) :
    ∀ x ∈ lengths, (x : Int) + (header : Int) ≤ (cap : Int) := by
  -- >>> GAP g4 (core): move the cast of each sum onto its two parts.
  push_cast at h
  exact h
  -- <<< GAP g4

/-- Witness: `nextSlot_last` on a buffer of four slots, from its last slot. -/
theorem nextSlot_last_witness : nextSlot 4 (by decide) ⟨3, by decide⟩ = ⟨0, by decide⟩ :=
  nextSlot_last 4 (by decide) ⟨3, by decide⟩ rfl

/-- Witness: `same_shard` on keys 7 and 11 over four shards. -/
theorem same_shard_witness : shardOf 4 (by decide) 7 = shardOf 4 (by decide) 11 :=
  same_shard 4 (by decide) 7 11 (by decide)

/-- Witness: `reported_le` on two reported lengths and a capacity of 8. -/
theorem reported_le_witness : ∀ x ∈ [3, 5], x ≤ 8 :=
  reported_le [3, 5] 8 (by decide)

/-- Witness: `reported_frames` on two payloads, a header of 4 and a capacity of 16. -/
theorem reported_frames_witness : ∀ x ∈ ([3, 5] : List Nat), (x : Int) + ((4 : Nat) : Int) ≤ ((16 : Nat) : Int) :=
  reported_frames [3, 5] 4 16 (by decide)

end RingAndShard
