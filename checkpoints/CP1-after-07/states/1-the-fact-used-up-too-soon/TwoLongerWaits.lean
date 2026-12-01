-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoLongerWaits
Checkpoint 1, proof-state reading task 1. A retry schedule `s` gives the wait `s k` before retry
`k`. If the schedule outgrows every deadline, then past any timeout `t` there is a retry that
waits longer than `t`, and a retry that waits longer still. The attempt below runs every step
without an error and stops at `sorry`. Read the goals at each step: after which step could no
tactic finish the proof?
-/
namespace TwoLongerWaits

/-- `h`: whatever deadline `d` you name, some retry waits longer than `d`. The goal: for every
timeout `t`, some retry `j` waits longer than `t`, and some retry `k` waits longer than `j`. -/
theorem two_longer_waits (s : Nat → Nat) :
    (∀ d : Nat, ∃ k : Nat, d < s k) → ∀ t : Nat, ∃ j k : Nat, t < s j ∧ s j < s k := by
  intro h t
  specialize h t
  obtain ⟨j, hj⟩ := h
  exists j
  sorry

end TwoLongerWaits
