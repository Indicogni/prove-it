-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# IhTooEarlyAttempt
A teammate's proof that the even numbers `2, 4, …, 2 * (n + 1)` add up to `(n + 1) * (n + 2)`, by
induction on `n`. The zero case goes through. The step case starts with `rw [ih]`, to use the
induction hypothesis at once, and Lean refuses that line. What did `rw` look for, and why is it
not in the goal yet? The sidecar `IhTooEarlyAttempt.check.toml` records the outcome.
-/
namespace IhTooEarlyAttempt

theorem sum_evens (n : ℕ) :
    ∑ i ∈ Finset.range (n + 1), (2 * i + 2) = (n + 1) * (n + 2) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [ih]
    ring

end IhTooEarlyAttempt
