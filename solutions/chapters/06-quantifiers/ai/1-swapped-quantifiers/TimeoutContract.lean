-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TimeoutContract
AI item 06-ai1. The team's timeout contract: every request gets a timeout that covers its cost. A
request is identified by a number `r`, and `cost r` is how many milliseconds it takes; `cost` can
be any function. The file models numbers only: it says nothing about a real scheduler or clock.
-/
namespace TimeoutContract

/-- The contract, as the team wrote it: for every request `r` there is a timeout `t` at least as
large as the cost of `r`. -/
-- >>> GAP g1 (ai): paste the assistant's theorem over this region, run the check, then fix.
theorem timeout_contract (cost : Nat → Nat) : ∀ r : Nat, ∃ t : Nat, cost r ≤ t := by
  intro r
  exact ⟨cost r, Nat.le_refl (cost r)⟩
-- <<< GAP g1

end TimeoutContract
