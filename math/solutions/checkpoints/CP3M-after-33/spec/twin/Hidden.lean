-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; moved here from the shipped `check.toml`, answer-leak lint).
  Twin of the CP3-M blank-page item, with order streams and batch sizes in place of sequences and
  steps. The prose "every order is a whole number of batches of b, and no batch size larger than b
  packs every order" is pinned by four reference streams (`cubeOrders` 6 and `counted` 3, which
  both order nothing on day 0; `steady` 2; `twoDay` 4, which is not affine and whose first two
  orders share 8), a family (`crates k`, k), three wrong batch sizes (`cubeOrders` 3: not the
  largest; `cubeOrders` 12: does not divide 6; `steady` 4: does not divide 14), a stream with no
  batch size (`idle`), a family of wrong ones (`crates (3 * k)`, k) and three consequences. The
  readings under `vacuity/extra/` are the primary's, renamed, including the first-two-orders
  reading (`batch_twoDay`) and the common-divisor reading `∀ c, (∀ n, c ∣ q n) → c ∣ b`
  (`not_batch_idle`). Interleaves the same lessons as the primary: 33-01, 33-04, 31-03, 12-03,
  06-04, 06-05, 12-02, 12-06.
-/
namespace Batches.Hidden
open Batches

/-- Witness: the family theorem applies at `k = 4`. -/
-- @lesson 12-02
theorem batch_crates_witness : BatchSize (crates 4) 4 :=
  batch_crates 4 (by decide)

/-- Witness: the family of wrong batch sizes applies at `k = 4`. -/
-- @lesson 12-02
theorem not_batch_tripled_witness : ¬ BatchSize (crates (3 * 4)) 4 :=
  not_batch_tripled 4 (by decide)

/-- Witness: both hypotheses of `batch_unique` hold at once, for `cubeOrders` and 6. -/
-- @lesson 12-02
theorem batch_unique_witness : (6 : ℕ) = 6 :=
  batch_unique cubeOrders 6 6 batch_cubeOrders batch_cubeOrders

/-- Witness: the three hypotheses of `batch_of_first` hold at once, for the odd multiples of 5. -/
-- @lesson 12-02
theorem batch_of_first_witness : BatchSize (crates 5) 5 :=
  batch_of_first (crates 5) 5 (fun n => ⟨2 * n + 1, rfl⟩) rfl (by decide)

/-- Witness: the hypothesis of `batch_dvd_add` holds, for `cubeOrders` and 6. -/
-- @lesson 12-02
theorem batch_dvd_add_witness : 6 ∣ cubeOrders 1 + cubeOrders 2 :=
  batch_dvd_add cubeOrders 6 batch_cubeOrders 1 2

end Batches.Hidden
