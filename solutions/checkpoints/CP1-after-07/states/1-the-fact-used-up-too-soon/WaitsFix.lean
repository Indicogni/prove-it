-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WaitsFix
Checkpoint 1, states task 1. `attempt/TwoLongerWaits.lean` tries this statement and runs out of
moves before the end. Here you prove the same statement: past any timeout there is a retry that
waits longer, and a retry that waits longer still.
-/
namespace WaitsFix

/-- `h`: whatever deadline `d` you name, some retry waits longer than `d`. The goal: for every
timeout `t`, some retry `j` waits longer than `t`, and some retry `k` waits longer than `j`. -/
theorem two_longer_waits (s : Nat → Nat) :
    (∀ d : Nat, ∃ k : Nat, d < s k) → ∀ t : Nat, ∃ j k : Nat, t < s j ∧ s j < s k := by
  -- >>> GAP g1 (read-state): prove the statement for every schedule
  intro h t
  obtain ⟨j, hj⟩ := h t
  obtain ⟨k, hk⟩ := h (s j)
  exact ⟨j, k, hj, hk⟩
  -- <<< GAP g1

end WaitsFix
