-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 35-02-ex2`): with `EventuallyBetween b a c` replaced by "b is
-- one of the reference objects" (`b = recip ∨ b = late`, now that the guard also lists the
-- `noncomputable def` object `recip`), the family `holds_const` is false at x = 1: the constant 1
-- differs from `recip` at index 1 (1 / 2) and from `late` at index 3 (0).

theorem refute_holds_const :
    ¬ ∀ x : ℝ, Squeeze.EventuallyBetween (fun _ => x) (fun _ => x) (fun _ => x) := by
  intro h
  have h1 := h 1
  unfold Squeeze.EventuallyBetween at h1
  rcases h1 with h1 | h1 <;>
  first
  | (have h3 := congrFun h1 3; simp [Squeeze.late] at h3)
  | (have h2 := congrFun h1 1; simp [Squeeze.recip] at h2 <;> norm_num at h2)
