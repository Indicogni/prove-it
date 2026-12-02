-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 21-gate-twin`): with `NeedsApproval p` replaced by
-- `p = everything ∨ p = steep`, a discount of 80 percent is above 70 but in neither list, so
-- `approval_of_gt` is false.

theorem refute_approval_of_gt :
    ¬ ∀ (p : Percent.Percent), 70 < p.val → Percent.NeedsApproval p := by
  intro h
  have h80 := h ⟨80, by decide⟩ (by decide)
  unfold Percent.NeedsApproval Percent.everything Percent.steep at h80
  simp at h80
