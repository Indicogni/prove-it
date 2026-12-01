-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BatchSizes
Core 03-04-ex2 (code variant). An export job splits `total` records into pages of `page`
records, and each page into batches of `batch` records. Both proofs chain divisibility facts
on `Nat` with `Nat.dvd_trans`. The file says nothing about how a real job splits its records.
-/
namespace BatchSizes

/-- If the batch size divides the page size, and the page size divides the total, then the
batch size divides the total: whole batches fill the export exactly. -/
theorem batch_divides_total (batch page total : Nat) (hb : batch ∣ page) (hp : page ∣ total) :
    batch ∣ total := by
  -- >>> GAP g1 (core): chain the two links, the link from batch first.
  exact Nat.dvd_trans hb hp
  -- <<< GAP g1

/-- Under the same two hypotheses, both the batch size and the page size divide the total. -/
theorem batch_and_page (batch page total : Nat) (hb : batch ∣ page) (hp : page ∣ total) :
    batch ∣ total ∧ page ∣ total := by
  -- >>> GAP g2 (core): build the pair of both facts in one step.
  exact ⟨Nat.dvd_trans hb hp, hp⟩
  -- <<< GAP g2

/-- Witness for `batch_divides_total`: batches of 2 records, pages of 10, a total of 100. -/
theorem batch_divides_total_witness : 2 ∣ 100 :=
  batch_divides_total 2 10 100 (by decide) (by decide)

/-- Witness for `batch_and_page`: batches of 5 records, pages of 20, a total of 60. -/
theorem batch_and_page_witness : 5 ∣ 60 ∧ 20 ∣ 60 :=
  batch_and_page 5 20 60 (by decide) (by decide)

end BatchSizes
