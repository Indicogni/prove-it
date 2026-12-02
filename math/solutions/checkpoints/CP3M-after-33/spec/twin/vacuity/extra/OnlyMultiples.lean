-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Only the first half of the prose, "every order is a whole number of batches of b": 1 packs every
-- order of every stream, so the kill `not_batch_cubeOrders_three` is false for it (3 packs too).
∀ n, b ∣ q n
theorem refute_not_batch_cubeOrders_three : ¬ ¬ Batches.BatchSize Batches.cubeOrders 3 :=
  fun h => h (fun n => Nat.dvd_trans (by decide) (Batches.six_dvd_cubeOrders n))
