-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A definition without the clause about 1: the constant map 0 respects every sum and every
-- product, so `kills_zero` is false for it.
(∀ a b : R, f (a + b) = f a + f b) ∧ ∀ a b : R, f (a * b) = f a * f b

theorem refute_kills_zero : ¬ ¬ StructuresGateTwin.IsRingHom (fun _ : ℤ => (0 : ℤ)) := by
  intro h
  apply h
  unfold StructuresGateTwin.IsRingHom
  refine ⟨?_, ?_⟩
  · intro a b
    rfl
  · intro a b
    rfl
