-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The divisibility read backwards, "every order divides b": the order 18 of `cubeOrders` does
-- not divide 6, so `batch_cubeOrders` is false for it.
(∀ n, q n ∣ b) ∧ ∀ c, (∀ n, c ∣ q n) → c ≤ b
theorem refute_batch_cubeOrders : ¬ Batches.BatchSize Batches.cubeOrders 6 :=
  fun h => absurd (h.1 2) (by decide)
