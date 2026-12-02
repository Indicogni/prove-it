-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ChecksumSwap
AI item 25-ai1. The packet checksum spec and an assistant's faster implementation, copied from
`output/Checksum.lean.txt` without its `@[implemented_by]` line, followed by the evidence you
prove and the replacement you write. The file leaves out packets longer than a list can hold and
the speed of either version: no proof here measures time.
-/
namespace ChecksumSwap

/-- The spec: the checksum of a packet is the sum of its bytes, modulo 256, one byte at a time. -/
def checksum : List Nat → Nat
  | [] => 0
  | b :: bs => (b + checksum bs) % 256

/-- The assistant's implementation, copied unchanged: two bytes per step. -/
def checksumPairs : List Nat → Nat
  | a :: b :: rest => (a + b + checksumPairs rest) % 256
  | _ => 0

/-- The assistant's lemma, copied unchanged. -/
theorem checksum_cons (b : Nat) (bs : List Nat) :
    checksum (b :: bs) = (b + checksum bs) % 256 := rfl

/-- The assistant's theorem, copied unchanged: the checksum always fits in one byte. -/
theorem checksum_lt (bs : List Nat) : checksum bs < 256 := by
  cases bs with
  | nil => decide
  | cons b bs =>
    rw [checksum_cons]
    omega

-- >>> GAP helpers (optional): your own definitions and lemmas
/-- The loop: carry the running checksum in `acc`, one byte at a time. -/
def checksumLoop : List Nat → Nat → Nat
  | [], acc => acc
  | b :: bs, acc => checksumLoop bs ((acc + b) % 256)

/-- The loop started at any running sum below 256 adds that sum to the spec's checksum. -/
theorem checksumLoop_eq (bytes : List Nat) (acc : Nat) (h : acc < 256) :
    checksumLoop bytes acc = (acc + checksum bytes) % 256 := by
  induction bytes generalizing acc with
  | nil =>
    simp only [checksumLoop, checksum]
    omega
  | cons b bs ih =>
    simp only [checksumLoop, checksum]
    rw [ih ((acc + b) % 256) (by omega)]
    omega
-- <<< GAP helpers

-- >>> GAP s1 (ai): a fast checksum: a loop with a running sum (write the loop in `helpers`)
def checksumFixed (bytes : List Nat) : Nat :=
  checksumLoop bytes 0
-- <<< GAP s1

/-- The evidence: on a three-byte packet the assistant's function and the spec disagree. -/
theorem pairs_differs : checksumPairs [1, 2, 3] ≠ checksum [1, 2, 3] := by
  -- >>> GAP g1 (ai): show the two functions give different checksums here
  decide
  -- <<< GAP g1

/-- The replacement computes the spec, on every packet. -/
theorem checksum_eq_checksumFixed (bytes : List Nat) : checksum bytes = checksumFixed bytes := by
  -- >>> GAP g2 (ai): prove it for every list of bytes
  unfold checksumFixed
  rw [checksumLoop_eq bytes 0 (by omega)]
  have h := checksum_lt bytes
  omega
  -- <<< GAP g2

/-- The two functions are equal. This is the statement `@[csimp]` accepts (lesson 25-04): with
the attribute on this theorem, compiled code may run `checksumFixed` wherever `checksum` appears,
and the swap rests on a proof instead of on trust. -/
theorem checksum_eq_fixed : @checksum = @checksumFixed := by
  funext bytes
  exact checksum_eq_checksumFixed bytes

end ChecksumSwap
