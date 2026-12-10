-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Selftest row 365: `./prove goals` on an induction with two alternatives. -/
namespace CaseSteps

theorem add_zero' (n : Nat) : n + 0 = n := by
  induction n with
  | zero => rfl
  | succ k ih => rfl

end CaseSteps
