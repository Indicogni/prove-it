-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TimeoutPerRequest
Core exercise (code lens) for lesson 06-05. A request is identified by a number `r`, and
`cost r` is how many milliseconds it takes; `cost` can be any function. The first theorem asks
for a timeout per request, the second for one timeout that covers a fixed nightly batch. The
file models numbers only: it says nothing about a real scheduler or clock.
-/
namespace TimeoutPerRequest

/-- The costs, in milliseconds, of the four requests in the nightly batch. -/
def nightly : List Nat := [450, 1200, 90, 700]

/-- For every request `r` there is a timeout at least as large as its cost. You do not know
`cost`; which expression can you still write down for `t`? -/
theorem per_request_budget (cost : Nat → Nat) : ∀ r : Nat, ∃ t : Nat, cost r ≤ t := by
  intro r
  -- >>> GAP g1 (core): give a timeout written in terms of r, and the proof that it covers the cost.
  exact ⟨cost r, Nat.le_refl (cost r)⟩
  -- <<< GAP g1

/-- One timeout covers every request of the nightly batch. -/
theorem nightly_has_one : ∃ t : Nat, ∀ r ∈ nightly, r ≤ t := by
  -- >>> GAP g2 (core): choose one timeout for the whole batch, then let Lean check every member.
  exact ⟨1200, by decide⟩
  -- <<< GAP g2

end TimeoutPerRequest
