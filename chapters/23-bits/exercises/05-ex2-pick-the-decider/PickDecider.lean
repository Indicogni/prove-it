-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PickDecider
Core exercise for lesson 23-05. Three claims from a log-file index and a ring buffer, one tactic
each. For each claim, pick the decider that reaches it with the least trust. The grader accepts
exactly one tactic per proof and every tactic of the lesson except `bv_decide` and `grind`.
-/
namespace PickDecider

/-- The midpoint of two 4-bit offsets, as first written: add, then halve. -/
def midNaive4 (lo hi : BitVec 4) : BitVec 4 := (lo + hi) / 2

/-- The safe midpoint of two 4-bit offsets: halve the gap, then add it to `lo`. -/
def midSafe4 (lo hi : BitVec 4) : BitVec 4 := lo + (hi - lo) / 2

/-- The slot of index `i` in a ring buffer of 1024 slots: keep the low ten bits. -/
def slot (i : UInt64) : UInt64 := i &&& 1023

/-- While both offsets stay in the lower half of the range, the naive midpoint is the safe one. -/
theorem naive_ok_low_half :
    ∀ lo hi : BitVec 4, lo ≤ hi → hi < 8 → midNaive4 lo hi = midSafe4 lo hi := by
  -- >>> GAP g1 (core): the claim for every pair of 4-bit offsets, in one tactic.
  sorry -- GAP
  -- <<< GAP g1

/-- The largest 64-bit index lands in the last slot of the ring. -/
theorem last_index_last_slot : slot (2 ^ 64 - 1) = 1023 := by
  -- >>> GAP g2 (core): the slot of the largest index, in one tactic.
  sorry -- GAP
  -- <<< GAP g2

/-- An offset aligned to a 4096-byte page is aligned to a 512-byte disk sector. -/
theorem sector_aligned (off : Nat) (h : off % 4096 = 0) : off % 512 = 0 := by
  -- >>> GAP g3 (core): the claim for every page-aligned offset, in one tactic.
  sorry -- GAP
  -- <<< GAP g3

/-- Witness: `sector_aligned` at the offset of the third page. -/
theorem sector_aligned_witness : 8192 % 512 = 0 :=
  sector_aligned 8192 (by decide)

end PickDecider
