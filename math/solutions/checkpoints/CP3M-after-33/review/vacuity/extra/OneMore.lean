-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "One cent more than the balance": it meets the "does not" half and `shortfall_bounds`, but
-- not an excess of two cents.
w = b + 1
theorem refute_overdrawn_examples :
    ¬ ((∀ b k : ℕ, Shortfall.Overdrawn b (b + k + 1)) ∧
      (∀ b k : ℕ, ¬ Shortfall.Overdrawn (b + k) b)) :=
  fun h => absurd (show 0 + 1 + 1 = 0 + 1 from h.1 0 1) (by decide)
