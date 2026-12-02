-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Every batch size that packs every order divides b" in place of "is at most b": on `idle` it
-- makes 0 the batch size, while the prose gives `idle` none (every batch size packs an empty
-- order), so `not_batch_idle` is false for it.
(∀ n, b ∣ q n) ∧ ∀ c, (∀ n, c ∣ q n) → c ∣ b
theorem refute_not_batch_idle : ¬ (∀ b : ℕ, ¬ Batches.BatchSize Batches.idle b) :=
  fun h => h 0 ⟨fun _ => ⟨0, rfl⟩, fun _ _ => ⟨0, rfl⟩⟩
