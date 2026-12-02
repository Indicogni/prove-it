-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A reading of finitely many fixed indices (term 5 at most term 4, and one bound for terms 0 to
-- 2): `not_bounded_of_exceeds` is false for it, at the sequence that is 0 for terms 0 to 6 and
-- then grows.
∃ b : Nat, Bounds b (u 0) ∧ Bounds b (u 1) ∧ Bounds b (u 2) ∧ Bounds (u 4) (u 5)
theorem refute_not_bounded_of_exceeds :
    ¬ ∀ u : Nat → Nat, (∀ m : Nat, ∃ n : Nat, m < u n) → ¬ Sequences.Bounded u := by
  intro h
  apply h (fun n => n - 6) (fun m => ⟨m + 7, by omega⟩)
  exact ⟨0, Nat.le_refl 0, Nat.le_refl 0, Nat.le_refl 0, Nat.le_refl 0⟩
