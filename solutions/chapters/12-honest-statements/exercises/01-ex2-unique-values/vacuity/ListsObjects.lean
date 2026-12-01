-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 12-01-ex2`): with `UniqueSortsTo` replaced by "xs is one
-- of the reference objects", the family `holds_pair` is false at n = 0.

theorem refute_holds_pair : ¬ ∀ n : Nat, UniqueValues.UniqueSortsTo [n, n] [n] := by
  intro h
  have h0 := h 0
  unfold UniqueValues.UniqueSortsTo UniqueValues.sample UniqueValues.sampleAnswer at h0
  simp at h0
