-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A reading of finitely many fixed indices (found by an adversarial reader of the first build):
-- it passes every other locked theorem, and `not_bounded_of_outgrows` is false for it, at the
-- schedule that waits 0 seconds for retries 0 to 5 and then grows.
∃ t : Nat, Covers t (s 0) ∧ Covers t (s 1) ∧ Covers t (s 2) ∧ Covers (s 3) (s 4)
theorem refute_not_bounded_of_outgrows :
    ¬ ∀ s : Nat → Nat, (∀ t : Nat, ∃ k : Nat, t < s k) → ¬ Timeouts.Bounded s := by
  intro h
  apply h (fun k => k - 5) (fun t => ⟨t + 6, by omega⟩)
  exact ⟨0, Nat.le_refl 0, Nat.le_refl 0, Nat.le_refl 0, Nat.le_refl 0⟩
