-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Every number that divides every term divides d" in place of "is at most d": on `zeros` it makes
-- 0 the step, while the prose gives `zeros` no step (every number divides every term), so
-- `not_step_zeros` is false for it.
(∀ n, d ∣ a n) ∧ ∀ e, (∀ n, e ∣ a n) → e ∣ d
theorem refute_not_step_zeros : ¬ (∀ d : ℕ, ¬ Steps.StepOf Steps.zeros d) :=
  fun h => h 0 ⟨fun _ => ⟨0, rfl⟩, fun _ _ => ⟨0, rfl⟩⟩
