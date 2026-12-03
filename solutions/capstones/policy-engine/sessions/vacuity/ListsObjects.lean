-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity capstone-policy-engine-sessions`): with `Inv g` replaced by
-- "g is the start", `inv_step` is false at the login of "t" from the start.

theorem refute_inv_step : ¬ ∀ (g h : Sessions.Gate) (e : Sessions.Event), Sessions.Inv g →
    Sessions.Step g e h → Sessions.Inv h := by
  intro h
  have h0 := h Sessions.Gate.start { issued := ["t"], active := ["t"], revoked := [] }
    (Sessions.Event.login "t") (by unfold Sessions.Inv; rfl)
    (Sessions.Step.login Sessions.Gate.start "t" (by simp [Sessions.Gate.start]))
  unfold Sessions.Inv Sessions.Gate.start at h0
  simp at h0
