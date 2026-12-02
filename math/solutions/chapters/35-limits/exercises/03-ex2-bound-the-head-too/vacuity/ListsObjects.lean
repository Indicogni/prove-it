-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 35-03-ex2`): with `Bounded a` replaced by "a is one of the
-- reference objects" (`a = alt`), the family `holds_const` is false at c = 0, where the constant 0
-- differs from `alt` at index 0.

theorem refute_holds_const : ¬ ∀ c : ℝ, BoundTheHead.Bounded (fun _ => c) := by
  intro h
  have h0 := h 0
  unfold BoundTheHead.Bounded at h0
  have e := congrFun h0 0
  simp [BoundTheHead.alt] at e
