-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A definition that lists the ticket's one overdrawing pair: it meets `shortfall_bounds` and the
-- "does not" half, but not "more than the balance, by any number of cents, overdraws it".
b = 3 ∧ w = 5
theorem refute_overdrawn_examples :
    ¬ ((∀ b k : ℕ, Shortfall.Overdrawn b (b + k + 1)) ∧
      (∀ b k : ℕ, ¬ Shortfall.Overdrawn (b + k) b)) :=
  fun h => absurd (show 0 = 3 ∧ 0 + 0 + 1 = 5 from h.1 0 0) (by decide)
