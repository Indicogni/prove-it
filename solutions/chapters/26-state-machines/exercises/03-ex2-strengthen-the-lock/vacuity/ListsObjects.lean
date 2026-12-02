-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard, `LockInv s := s = start`: inv_step fails, since a request from the start leaves
-- one request waiting, and that state is not the start.
namespace LockInvariantVacuity

theorem refute_inv_step : ¬ (∀ (s t : LockInvariant.Lock) (a : LockInvariant.Act),
    LockInvariant.LockInv s → LockInvariant.Step s a t → LockInvariant.LockInv t) := by
  intro h
  have hBad := h LockInvariant.start _ LockInvariant.Act.ask rfl
    (LockInvariant.Step.ask LockInvariant.start)
  have hW := congrArg LockInvariant.Lock.waiting hBad
  revert hW
  decide

end LockInvariantVacuity
