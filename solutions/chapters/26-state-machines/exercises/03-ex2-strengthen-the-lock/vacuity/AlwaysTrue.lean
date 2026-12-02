-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard, `LockInv s := True`: inv_safe fails at a state with two holders, which True
-- allows and no run reaches.
namespace LockInvariantVacuity

theorem refute_inv_safe : ¬ (∀ (s : LockInvariant.Lock),
    LockInvariant.LockInv s → LockInvariant.AtMostOneHolder s) := by
  intro h
  have hBad := h { waiting := 0, free := 0, grants := 0, holders := 2, releases := 0 }
    (by unfold LockInvariant.LockInv; trivial)
  revert hBad
  unfold LockInvariant.AtMostOneHolder
  decide

end LockInvariantVacuity
