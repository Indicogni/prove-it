-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WorkerPool
Core exercise (code lens) for lesson 12-02. A teammate wrote three rules for a worker pool and
proved several theorems from them; every one built green. You find out why, then prove the theorem
for the corrected rules.
-/
namespace WorkerPool

/-- The teammate's rules: at least 10 workers (`hMin`), 4 cores for each worker (`hCores`), and at
most 32 cores on the machine (`hMax`). -/
-- >>> GAP g1 (core): show that no pool meets all three rules.
theorem pool_rules_clash (workers cores : Nat) (hMin : 10 ≤ workers)
    (hCores : 4 * workers ≤ cores) (hMax : cores ≤ 32) : False := by
  omega
-- <<< GAP g1

/-- The corrected rules move the pool to a machine with at most 64 cores. Then the pool has at
most 16 workers, and the machine has at least 40 cores. -/
-- >>> GAP g2 (core): prove both bounds from the corrected rules.
theorem pool_fits (workers cores : Nat) (hMin : 10 ≤ workers)
    (hCores : 4 * workers ≤ cores) (hMax : cores ≤ 64) : workers ≤ 16 ∧ 40 ≤ cores := by
  omega
-- <<< GAP g2

/-- Witness for `pool_fits`: the theorem applied to one pool that meets all three corrected rules
at once. The statement is the theorem's conclusion at that pool. -/
-- >>> GAP g3 (core): apply pool_fits to that pool, with a proof of each rule there.
theorem pool_fits_witness : (10 : Nat) ≤ 16 ∧ 40 ≤ 40 :=
  pool_fits 10 40 (by decide) (by decide) (by decide)
-- <<< GAP g3

end WorkerPool
