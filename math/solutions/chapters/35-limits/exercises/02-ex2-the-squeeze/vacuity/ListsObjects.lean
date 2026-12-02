-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 35-02-ex2`): with `EventuallyBetween b a c` replaced by "b is
-- one of the reference objects" (`b = late`), the family `holds_const` is false at x = 1, where the
-- constant 1 differs from `late` at index 3.

theorem refute_holds_const :
    ¬ ∀ x : ℝ, Squeeze.EventuallyBetween (fun _ => x) (fun _ => x) (fun _ => x) := by
  intro h
  have h1 := h 1
  unfold Squeeze.EventuallyBetween at h1
  have h3 := congrFun h1 3
  simp [Squeeze.late] at h3
