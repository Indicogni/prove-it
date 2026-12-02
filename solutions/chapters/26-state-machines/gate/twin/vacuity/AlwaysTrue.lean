-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 26-gate-twin`): with `RingInv` replaced by `True`,
-- `ringInv_safe` is false: a state with two writers appending satisfies `True`.

theorem refute_ringInv_safe :
    ¬ ∀ s : TokenRing.Ring, TokenRing.RingInv s → TokenRing.MutualExclusion s := by
  intro h
  exact absurd (h { idle := 0, holders := 0, inCS := 2, inFlight := 0, mode := TokenRing.Mode.running }
    (by unfold TokenRing.RingInv; trivial)) (by unfold TokenRing.MutualExclusion; decide)
