---
id: 03-04-ex2
tier: core
minutes: 8
lesson: 03-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Batch sizes

An export job splits `total` records into pages of `page` records, and each page into batches of `batch` records. Two facts about those sizes are given as hypotheses: `hb : batch ∣ page` and `hp : page ∣ total`. Fill both GAPs.

Each proof starts after `by`, so each GAP is one `exact` step: `exact` followed by a value (lesson 03-02). A value written alone after `by`, such as `⟨…, …⟩`, is an error: Lean reads the line as a tactic, and a value is not one.

1. `batch_divides_total`: prove `batch ∣ total`, so whole batches fill the export exactly. Write `exact Nat.dvd_trans` with the two links, and mind their order.
2. `batch_and_page`: prove both `batch ∣ total` and `page ∣ total` at once. A proof of an "and" is a pair (lesson 03-02): write `exact ⟨…, …⟩`, the two halves in the order of the goal.

Each theorem has a witness at the end of the file: the theorem applied to concrete sizes, which `./prove check` proves once your proofs are done.

This is the code variant. The math variant, 03-04-ex2m, practises the same skill on a chain of divisors; do either.

Repo path: `chapters/03-statements-are-types/exercises/04-ex2-batch-sizes/BatchSizes.lean`

Done when: `./prove check 03-04-ex2` prints "goal met: pass".
