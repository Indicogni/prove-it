-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The swapped order "each wait has some timeout that covers it" (hand mutant M5): every schedule
-- satisfies it, so the kill `not_bounded_backoff` is false.
∀ k : Nat, ∃ t : Nat, Covers t (s k)
theorem refute_not_bounded_backoff : ¬ ¬ Timeouts.Bounded Timeouts.backoff :=
  fun h => h (fun k => ⟨Timeouts.backoff k, Nat.le_refl _⟩)
