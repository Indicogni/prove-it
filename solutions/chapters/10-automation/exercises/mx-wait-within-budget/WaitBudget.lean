-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WaitBudget
Mixed item for chapter 10. A retry schedule is a list of delays in milliseconds, and `totalWait`
adds them up. If no single delay is above 10 ms, the whole schedule waits at most 10 ms per
retry. The model is a list of numbers; it says nothing about clocks or a running client.
-/
namespace WaitBudget

/-- The total wait of a retry schedule: the sum of its delays. -/
def totalWait : List Nat → Nat
  | [] => 0
  | d :: ds => d + totalWait ds

/-- A schedule whose delays are each at most 10 ms waits at most 10 ms per delay in total. -/
theorem totalWait_le (xs : List Nat) (h : ∀ x ∈ xs, x ≤ 10) :
    totalWait xs ≤ 10 * xs.length := by
  -- >>> GAP g1 (mixed): prove it for every schedule xs.
  induction xs with
  | nil => simp [totalWait]
  | cons y ys ih =>
    simp at h
    simp [totalWait]
    have := ih h.2
    omega
  -- <<< GAP g1

/-- Witness: `totalWait_le` applied to the schedule `[3, 10]`, whose delays are both at most
10 ms; `decide` checks that hypothesis for this closed list. -/
theorem totalWait_le_witness : totalWait [3, 10] ≤ 10 * [3, 10].length :=
  totalWait_le [3, 10] (by decide)

end WaitBudget
