-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard: `DurRel` as "equal, or the two pairs of `rel_ref`" lists the reference instance;
-- `rel_family` is false for it at h = m = 0.
x = y ∨ (x = (1, 0) ∧ y = (0, 60)) ∨ (x = (0, 60) ∧ y = (1, 0))
theorem refute_rel_family : ¬ ∀ h m : Nat, Durations.DurRel (h + 1, m) (h, m + 60) := by
  intro h
  have h0 := h 1 0
  unfold Durations.DurRel at h0
  simp at h0
