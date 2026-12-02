-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "No larger batch packs the first two orders" in place of "every order": `twoDay` starts 8, 8,
-- so 8 would have to be at most 4, and `batch_twoDay` is false for it.
(∀ n, b ∣ q n) ∧ ∀ c, c ∣ q 0 → c ∣ q 1 → c ≤ b
theorem refute_batch_twoDay : ¬ Batches.BatchSize Batches.twoDay 4 :=
  fun h => absurd (h.2 8 ⟨1, rfl⟩ ⟨1, rfl⟩) (by decide)
