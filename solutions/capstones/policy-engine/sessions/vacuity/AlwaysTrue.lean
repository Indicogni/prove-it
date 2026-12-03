-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity capstone-policy-engine-sessions`): with `Inv g` replaced by
-- `True`, `inv_safe` is false at a state where the token "t" is both revoked and active.

theorem refute_inv_safe : ¬ ∀ (g : Sessions.Gate), Sessions.Inv g → Sessions.Safe g := by
  intro h
  have h0 := h { issued := [], active := ["t"], revoked := ["t"] } (by unfold Sessions.Inv; trivial)
  exact h0 "t" (by simp) (by simp)
