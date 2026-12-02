-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The batch size read as the second order (it is 6 for `cubeOrders`, by coincidence): the second
-- order of `steady` is 14, not 2, so `batch_steady` is false for it.
b = q 1
theorem refute_batch_steady : ¬ Batches.BatchSize Batches.steady 2 :=
  fun h => absurd (show 2 = Batches.steady 1 from h) (by decide)
