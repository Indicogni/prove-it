-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SeqFix
Checkpoint CP3-S, states task 2. `attempt/SeqAttempt.lean` tries to prove that the next sequence
number is always larger, and fails. Here you prove the claim under a hypothesis on `s`. Nothing here
says how the replay check should compare numbers that have wrapped.
-/
namespace SeqFix

/-- The sequence number after `s`. Sequence numbers wrap on purpose: after the largest `UInt64`,
numbering starts again at 0, so a long-lived connection never runs out of them. -/
def nextSeq (s : UInt64) : UInt64 := s + 1

/-- If some word is larger than `s`, the next sequence number is larger than `s`. -/
theorem nextSeq_gt_of_lt (s t : UInt64) (h : s < t) : s < nextSeq s := by
  -- >>> GAP g1 (read-state): prove the claim for every `s` below some word
  have h1 : (1 : UInt64).toNat = 1 := rfl
  have ht := UInt64.toNat_lt t
  unfold nextSeq
  rw [UInt64.lt_iff_toNat_lt] at h
  rw [UInt64.lt_iff_toNat_lt, UInt64.toNat_add, h1]
  omega
  -- <<< GAP g1

/-- Witness: sequence number 41 is below 42, so the theorem is about real numbers. -/
theorem nextSeq_gt_of_lt_witness : (41 : UInt64) < nextSeq 41 :=
  nextSeq_gt_of_lt 41 42 (by decide)

end SeqFix
