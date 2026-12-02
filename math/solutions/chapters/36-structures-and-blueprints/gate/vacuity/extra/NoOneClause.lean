-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A definition without the clause about 1 (the clause a group homomorphism gets for free, but a
-- monoid homomorphism does not): the constant map 0 respects every product, so `kills_zero` is
-- false for it.
∀ a b : M, f (a * b) = f a * f b

theorem refute_kills_zero : ¬ ¬ StructuresGate.IsMonoidHom (fun _ : ℕ => (0 : ℕ)) := by
  intro h
  apply h
  unfold StructuresGate.IsMonoidHom
  intro a b
  rfl
