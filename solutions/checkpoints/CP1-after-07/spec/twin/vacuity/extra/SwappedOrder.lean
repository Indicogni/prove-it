-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The swapped order "each term has some number that bounds it" (hand mutant M5): every sequence
-- satisfies it, so the kill `not_bounded_a` is false.
∀ n : Nat, ∃ b : Nat, Bounds b (u n)
theorem refute_not_bounded_a : ¬ ¬ Sequences.Bounded Sequences.a :=
  fun h => h (fun n => ⟨Sequences.a n, Nat.le_refl _⟩)
