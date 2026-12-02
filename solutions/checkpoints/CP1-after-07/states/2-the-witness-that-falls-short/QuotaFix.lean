-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuotaFix
Checkpoint 1, states task 2. `attempt/QuotaReaches.lean` tries this statement and fails in its
last line. Here you prove the same statement: for any number of requests, some window allows at
least that many.
-/
namespace QuotaFix

/-- The number of requests a client may send in window `w`: 1 in window 0, then 4 more in each
later window. -/
def quota (w : Nat) : Nat := 4 * w + 1

/-- For any number of requests `n`, some window allows at least `n`. -/
theorem some_window_allows (n : Nat) : ∃ w : Nat, n ≤ quota w := by
  -- >>> GAP g1 (read-state): prove the statement for every number of requests
  exists n
  unfold quota
  omega
  -- <<< GAP g1

end QuotaFix
