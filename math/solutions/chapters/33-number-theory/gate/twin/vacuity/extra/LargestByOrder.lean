-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Largest" read with `≤` instead of "divides": right for every pair except 0 and 0, which have no
-- largest common divisor. `holds_ref2` is false for it.
d ∣ a ∧ d ∣ b ∧ ∀ e, e ∣ a → e ∣ b → e ≤ d

theorem refute_holds_ref2 : ¬ PrimesAndResiduesTwin.IsGcd 0 0 0 := by
  unfold PrimesAndResiduesTwin.IsGcd
  intro h
  obtain ⟨_, _, hmax⟩ := h
  have h1 := hmax 1 ⟨0, by omega⟩ ⟨0, by omega⟩
  omega
