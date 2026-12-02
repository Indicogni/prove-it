-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (AUTHORING §7.10): with `businessHours` replaced by `True`, the locked
-- `hours_examples` is false: hour 8 must not be a business hour.
theorem CardFee.refute_hours_examples_true :
    ¬ ((∀ t, 9 ≤ t → t ≤ 17 → CardFee.businessHours t) ∧ ¬ CardFee.businessHours 8 ∧
      ¬ CardFee.businessHours 18) := by
  intro h
  exact h.2.1 (by unfold CardFee.businessHours; trivial)
