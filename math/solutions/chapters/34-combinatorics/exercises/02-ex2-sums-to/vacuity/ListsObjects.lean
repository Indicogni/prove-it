-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 34-02-ex2`): with `SumsTo f g` replaced by "f is one of the
-- reference objects", the family `holds_const` is false at c = 1, where the constant function 1
-- differs from `doubled` and from `pairsTotal` at 0.

theorem refute_holds_const :
    ¬ ∀ c : ℕ, RunningSums.SumsTo (fun _ => c) (fun n => n * c) := by
  intro h
  have h1 := h 1
  unfold RunningSums.SumsTo at h1
  rcases h1 with h1 | h1
  · have h0 := congrFun h1 0
    unfold RunningSums.doubled at h0
    omega
  · have h0 := congrFun h1 0
    unfold RunningSums.pairsTotal at h0
    omega
