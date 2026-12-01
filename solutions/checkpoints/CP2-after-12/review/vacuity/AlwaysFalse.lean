-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (AUTHORING §7.10): with `businessHours` replaced by `False`, the locked
-- `hours_examples` is false: hour 9 must be a business hour.
theorem CardFee.refute_hours_examples :
    ¬ ((∀ t, 9 ≤ t → t ≤ 17 → CardFee.businessHours t) ∧ ¬ CardFee.businessHours 8 ∧
      ¬ CardFee.businessHours 18) := by
  intro h
  exact h.1 9 (by decide) (by decide)
