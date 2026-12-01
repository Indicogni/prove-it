-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard, `Inv w := True`: inv_weak fails at a wallet holding 200 in checking, which True
-- allows and no run reaches.
namespace WriteTheInvariantVacuity

theorem refute_inv_weak : ¬ (∀ (w : WriteTheInvariant.Wallet),
    WriteTheInvariant.Inv w → WriteTheInvariant.Weak w) := by
  intro h
  have hBad := h { checking := 200, savings := 0, inTransit := 0 }
    (by unfold WriteTheInvariant.Inv; trivial)
  revert hBad
  unfold WriteTheInvariant.Weak
  decide

end WriteTheInvariantVacuity
