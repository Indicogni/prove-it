-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Some order" for "every order": 7 divides the first order of `cubeOrders`, which is 0, and 7 is
-- larger than 6, so `batch_cubeOrders` is false for it.
(∃ n, b ∣ q n) ∧ ∀ c, (∃ n, c ∣ q n) → c ≤ b
theorem refute_batch_cubeOrders : ¬ Batches.BatchSize Batches.cubeOrders 6 :=
  fun h => absurd (h.2 7 ⟨0, by decide⟩) (by decide)
