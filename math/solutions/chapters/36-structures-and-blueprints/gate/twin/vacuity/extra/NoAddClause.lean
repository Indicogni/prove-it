-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A definition without the clause about sums: squaring sends 1 to 1 and respects products, so
-- `kills_square` is false for it.
f 1 = 1 ∧ ∀ a b : R, f (a * b) = f a * f b

theorem refute_kills_square : ¬ ¬ StructuresGateTwin.IsRingHom (fun z : ℤ => z ^ 2) := by
  intro h
  apply h
  unfold StructuresGateTwin.IsRingHom
  refine ⟨?_, ?_⟩
  · decide
  · intro a b
    exact Int.mul_pow
