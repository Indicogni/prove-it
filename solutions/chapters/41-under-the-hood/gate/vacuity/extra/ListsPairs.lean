-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 41-gate`): `IntRel` as "equal, or the two pairs of
-- `rel_ref`" lists the reference instance; `rel_family` is false for it at a = b = 0, k = 1.
x = y ∨ (x = (5, 2) ∧ y = (4, 1)) ∨ (x = (4, 1) ∧ y = (5, 2))
theorem refute_rel_family : ¬ ∀ a b k : Nat, IntQuot.IntRel (a, b) (a + k, b + k) := by
  intro h
  have h0 := h 0 0 1
  unfold IntQuot.IntRel at h0
  simp at h0
