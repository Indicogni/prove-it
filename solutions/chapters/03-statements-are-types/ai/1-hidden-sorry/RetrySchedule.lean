-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RetrySchedule
AI item 03-ai1. An assistant claimed that the HTTP client's retry schedule stays under a
1000 ms cap. Its file is `output/Proof.lean.txt`; this file is yours. The schedule is copied
unchanged. You write two theorems: the evidence about the assistant's helper claim, and an
honest statement of what the schedule as shipped satisfies.
-/
namespace RetrySchedule

/-- The delays, in milliseconds, before each retry of a failed request. -/
def retryDelays : List Nat := [100, 200, 400, 800, 1600]

/-- The evidence: what the assistant's helper claim computes to. -/
-- >>> GAP g1 (ai): show that "every delay is under 1000" computes to false.
theorem helper_is_false : retryDelays.all (· < 1000) = false :=
  by decide
-- <<< GAP g1

/-- The honest claim: every delay is under 2000 ms, and there are five retries. -/
-- >>> GAP g2 (ai): prove both halves of the pair.
theorem delays_under_two_seconds :
    retryDelays.all (· < 2000) = true ∧ retryDelays.length = 5 :=
  ⟨by decide, by rfl⟩
-- <<< GAP g2

end RetrySchedule
