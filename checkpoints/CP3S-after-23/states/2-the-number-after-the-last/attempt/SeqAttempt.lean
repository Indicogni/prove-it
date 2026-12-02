-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SeqAttempt
A teammate's attempt, for checkpoint CP3-S. A message queue numbers the messages of a connection
with 64-bit sequence numbers. The teammate wants a lemma for the code that detects replayed
messages: the next sequence number is larger than the current one. They moved the claim to `Nat`
with the lemmas of lesson 23-01, and `omega` refused. Read the state after each line.
-/
namespace SeqAttempt

/-- The sequence number after `s`. Sequence numbers wrap on purpose: after the largest `UInt64`,
numbering starts again at 0, so a long-lived connection never runs out of them. -/
def nextSeq (s : UInt64) : UInt64 := s + 1

/-- The teammate's claim: the next sequence number is larger than the current one. -/
theorem nextSeq_gt (s : UInt64) : s < nextSeq s := by
  unfold nextSeq
  rw [UInt64.lt_iff_toNat_lt]
  rw [UInt64.toNat_add]
  have h1 : (1 : UInt64).toNat = 1 := rfl
  rw [h1]
  omega

end SeqAttempt
