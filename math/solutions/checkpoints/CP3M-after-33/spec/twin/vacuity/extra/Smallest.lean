-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "No smaller batch size" for "no larger one": 1 packs every order and is smaller than 6, so
-- `batch_cubeOrders` is false for it.
(∀ n, b ∣ q n) ∧ ∀ c, (∀ n, c ∣ q n) → b ≤ c
theorem refute_batch_cubeOrders : ¬ Batches.BatchSize Batches.cubeOrders 6 :=
  fun h => absurd (h.2 1 (fun n => Nat.one_dvd _)) (by decide)
