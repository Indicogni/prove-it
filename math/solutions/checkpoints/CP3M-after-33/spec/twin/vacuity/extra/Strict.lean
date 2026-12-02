-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A strict bound: b itself packs every order, and b < b is false, so no batch size exists and
-- `batch_cubeOrders` is false for it.
(∀ n, b ∣ q n) ∧ ∀ c, (∀ n, c ∣ q n) → c < b
theorem refute_batch_cubeOrders : ¬ Batches.BatchSize Batches.cubeOrders 6 :=
  fun h => absurd (h.2 6 h.1) (by decide)
