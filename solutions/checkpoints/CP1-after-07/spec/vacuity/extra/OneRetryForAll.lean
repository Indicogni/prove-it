-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "One retry is covered by every timeout": no wait of `flat` is covered by the timeout 0, so the
-- reference object `bounded_flat` is false.
∃ k : Nat, ∀ t : Nat, Covers t (s k)
theorem refute_bounded_flat : ¬ Timeouts.Bounded Timeouts.flat := by
  intro ⟨k, hk⟩
  have h0 := hk 0
  simp [Timeouts.Covers, Timeouts.flat] at h0
