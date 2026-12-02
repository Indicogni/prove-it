-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Right only where `shortfall_bounds` looks: it agrees with `b < w` for withdrawals of at most 500
-- cents and calls every larger withdrawal overdrawn, so 600 cents from a balance of 1000 overdraws.
-- The "does not" half, for every balance, is false for it at `b = 600`, `k = 400`.
b < w ∨ 500 < w
theorem refute_overdrawn_examples :
    ¬ ((∀ b k : ℕ, Shortfall.Overdrawn b (b + k + 1)) ∧
      (∀ b k : ℕ, ¬ Shortfall.Overdrawn (b + k) b)) :=
  fun h => h.2 600 400 (Or.inr (by decide))
