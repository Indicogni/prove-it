-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MaxLatency
Mixed item 20-mx. A monitoring job keeps the latencies of the last requests, in milliseconds,
and reports the slowest with a `for` loop. Two facts make "the slowest" mean what a reader
expects: no sample is above the report, and some sample reaches it. What does the report say
for an empty batch, and why does the second fact need a hypothesis?
-/
namespace MaxLatency

/-- The largest latency in `samples`, or 0 for an empty batch. -/
def maxLatency (samples : Array Nat) : Nat := Id.run do
  let mut best := 0
  for x in samples do
    best := max best x
  return best

-- >>> GAP helpers (mixed): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

/-- No sample is above the report. -/
theorem le_maxLatency (samples : Array Nat) : ∀ x ∈ samples.toList, x ≤ maxLatency samples := by
  -- >>> GAP g1 (mixed): prove that every sample is at most the report.
  sorry -- GAP
  -- <<< GAP g1

/-- In a batch with at least one sample, some sample reaches the report. -/
theorem maxLatency_attained (samples : Array Nat) (h : samples.toList ≠ []) :
    ∃ x ∈ samples.toList, maxLatency samples ≤ x := by
  -- >>> GAP g2 (mixed): name a sample that is at least the report.
  sorry -- GAP
  -- <<< GAP g2

/-- The hypothesis of `maxLatency_attained` holds for a real batch. -/
theorem maxLatency_attained_witness :
    ∃ x ∈ (#[120, 340, 95] : Array Nat).toList, maxLatency #[120, 340, 95] ≤ x := by
  apply maxLatency_attained
  -- >>> GAP g3 (mixed): show that this batch is not empty.
  sorry -- GAP
  -- <<< GAP g3

end MaxLatency
