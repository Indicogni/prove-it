-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuotaReaches
Checkpoint 1, proof-state reading task 2. A rate limiter allows `quota w` requests in window `w`.
For any number of requests, some window allows at least that many. The attempt below picks a
window, unfolds the quota and hands the rest to `omega`, which reports an error. Read the step
list and the error: after which step could no tactic finish the proof?
-/
namespace QuotaReaches

/-- The number of requests a client may send in window `w`: 1 in window 0, then 4 more in each
later window. -/
def quota (w : Nat) : Nat := 4 * w + 1

/-- For any number of requests `n`, some window allows at least `n`. -/
theorem some_window_allows (n : Nat) : ∃ w : Nat, n ≤ quota w := by
  exists n / 4
  unfold quota
  omega

end QuotaReaches
