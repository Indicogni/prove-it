-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "No larger number divides the first two terms" in place of "every term": `pairs` starts 6, 6,
-- so 6 would have to be at most 2, and `step_pairs` is false for it.
(∀ n, d ∣ a n) ∧ ∀ e, e ∣ a 0 → e ∣ a 1 → e ≤ d
theorem refute_step_pairs : ¬ Steps.StepOf Steps.pairs 2 :=
  fun h => absurd (h.2 6 ⟨1, rfl⟩ ⟨1, rfl⟩) (by decide)
