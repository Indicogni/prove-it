-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Only the first order is tested: it is 0 for `cubeOrders`, every number divides it, and 7 is
-- larger than 6, so `batch_cubeOrders` is false for it.
b ∣ q 0 ∧ ∀ c, c ∣ q 0 → c ≤ b
theorem refute_batch_cubeOrders : ¬ Batches.BatchSize Batches.cubeOrders 6 :=
  fun h => absurd (h.2 7 (by decide)) (by decide)
