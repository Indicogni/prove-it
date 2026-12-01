-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard, `Inv w := w = start`: inv_step fails, since sending 1 from the start puts 1 in
-- transit, and the result is no longer the start.
namespace WriteTheInvariantVacuity

theorem refute_inv_step : ¬ (∀ (w : WriteTheInvariant.Wallet) (e : WriteTheInvariant.Event),
    WriteTheInvariant.Inv w → WriteTheInvariant.Inv (WriteTheInvariant.step w e)) := by
  intro h
  have hBad := h WriteTheInvariant.start (WriteTheInvariant.Event.send 1) rfl
  have hT := congrArg WriteTheInvariant.Wallet.inTransit hBad
  revert hT
  decide

end WriteTheInvariantVacuity
