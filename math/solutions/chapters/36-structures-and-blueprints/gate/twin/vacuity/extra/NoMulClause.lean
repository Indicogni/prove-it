-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A definition without the clause about products. Every map out of ℤ that respects 1 and sums is
-- a ring homomorphism, so only a map out of ℤ × ℤ tells this definition apart: the shear
-- `(a, b) ↦ (2 * a - b, b)`, so `kills_shear` is false for it.
f 1 = 1 ∧ ∀ a b : R, f (a + b) = f a + f b

theorem refute_kills_shear :
    ¬ ¬ StructuresGateTwin.IsRingHom (fun p : ℤ × ℤ => (2 * p.1 - p.2, p.2)) := by
  intro h
  apply h
  unfold StructuresGateTwin.IsRingHom
  refine ⟨?_, ?_⟩
  · decide
  · intro a b
    obtain ⟨a1, a2⟩ := a
    obtain ⟨b1, b2⟩ := b
    simp only [Prod.mk_add_mk, Prod.mk.injEq, and_true]
    omega
