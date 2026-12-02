-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The constant-only reading "every wait is the same": `cycle` waits 1 second, then 2, so the
-- reference object `bounded_cycle` is false.
∃ t : Nat, ∀ k : Nat, s k = t
theorem refute_bounded_cycle : ¬ Timeouts.Bounded Timeouts.cycle := by
  intro ⟨t, ht⟩
  have h0 := ht 0
  have h1 := ht 1
  simp [Timeouts.cycle] at h0 h1
  omega
