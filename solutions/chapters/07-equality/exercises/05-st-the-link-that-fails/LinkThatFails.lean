-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LinkThatFails
Read-the-state item 07-05-st. The teammate's batch count from `demos/BatchCalcAttempt.lean`:
`n + 1` batches of `k` items hold `k + k * n` items. Lean refused one link of the teammate's
`calc`. The links are written for you here; each reason is a GAP. Three of the teammate's four
reasons are right as written.
-/
namespace LinkThatFails

/-- `n + 1` batches of `k` items, counted as one batch plus `n` more. -/
theorem batch_items (n k : Nat) : (n + 1) * k = k + k * n := by
  calc (n + 1) * k
      = n * k + 1 * k := by
        -- >>> GAP g1 (read-state): the reason for the first link.
        rw [Nat.add_mul]
        -- <<< GAP g1
    _ = n * k + k := by
        -- >>> GAP g2 (read-state): the reason for the second link.
        rw [Nat.one_mul]
        -- <<< GAP g2
    _ = k + n * k := by
        -- >>> GAP g3 (read-state): the reason for the third link.
        rw [Nat.add_comm]
        -- <<< GAP g3
    _ = k + k * n := by
        -- >>> GAP g4 (read-state): the reason for the fourth link.
        rw [Nat.mul_comm n k]
        -- <<< GAP g4

end LinkThatFails
