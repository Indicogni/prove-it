-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard, the item's own regression: `Inv g` written as `Safe g` alone, the first try the
-- README warns about. `inv_step` is false for it at the counterexample to induction.
Safe g
theorem refute_inv_step : ¬ ∀ (g h : Sessions.Gate) (e : Sessions.Event), Sessions.Inv g →
    Sessions.Step g e h → Sessions.Inv h := by
  intro h
  have h0 := h { issued := [], active := [], revoked := ["t"] }
    { issued := ["t"], active := ["t"], revoked := ["t"] } (Sessions.Event.login "t")
    (by unfold Sessions.Inv Sessions.Safe; intro s _ hs; simp at hs)
    (Sessions.Step.login { issued := [], active := [], revoked := ["t"] } "t" (by simp))
  unfold Sessions.Inv Sessions.Safe at h0
  exact h0 "t" (by simp) (by simp)
