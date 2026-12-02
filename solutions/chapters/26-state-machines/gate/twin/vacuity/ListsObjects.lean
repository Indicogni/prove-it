-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 26-gate-twin`): with `RingInv s` replaced by
-- `s = oneAppending`, the start state is not in the list, so `ringInv_start` is false.

theorem refute_ringInv_start : ¬ ∀ n : Nat, TokenRing.RingInv (TokenRing.start n) := by
  intro h
  have h2 := h 2
  unfold TokenRing.RingInv at h2
  cases h2
