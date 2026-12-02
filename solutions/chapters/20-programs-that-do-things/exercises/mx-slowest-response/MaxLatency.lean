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
/-- The loop is a left fold of `max` from 0. -/
theorem maxLatency_eq_foldl (samples : Array Nat) :
    maxLatency samples = samples.toList.foldl max 0 := by
  simp [maxLatency]

/-- The fold never ends below its starting value. -/
theorem le_foldl_max (xs : List Nat) (acc : Nat) : acc ≤ xs.foldl max acc := by
  induction xs generalizing acc with
  | nil => simp
  | cons x xs ih =>
    rw [List.foldl_cons]
    have := ih (max acc x)
    omega

/-- Every element is at most the fold, whatever the starting value. -/
theorem mem_le_foldl_max (xs : List Nat) (acc : Nat) : ∀ x ∈ xs, x ≤ xs.foldl max acc := by
  induction xs generalizing acc with
  | nil => simp
  | cons y ys ih =>
    intro x hx
    rw [List.foldl_cons]
    rcases List.mem_cons.mp hx with h | h
    · have := le_foldl_max ys (max acc y)
      omega
    · exact ih (max acc y) x h

/-- The fold ends at its starting value or at an element. -/
theorem foldl_max_cases (xs : List Nat) (acc : Nat) :
    xs.foldl max acc = acc ∨ xs.foldl max acc ∈ xs := by
  induction xs generalizing acc with
  | nil => simp
  | cons y ys ih =>
    rw [List.foldl_cons]
    rcases ih (max acc y) with h | h
    · rw [h]
      by_cases hy : acc ≤ y
      · right
        have hm : max acc y = y := by omega
        rw [hm]
        exact List.mem_cons_self
      · left
        omega
    · right
      exact List.mem_cons_of_mem y h
-- <<< GAP helpers

/-- No sample is above the report. -/
theorem le_maxLatency (samples : Array Nat) : ∀ x ∈ samples.toList, x ≤ maxLatency samples := by
  -- >>> GAP g1 (mixed): prove that every sample is at most the report.
  rw [maxLatency_eq_foldl]
  exact mem_le_foldl_max samples.toList 0
  -- <<< GAP g1

/-- In a batch with at least one sample, some sample reaches the report. -/
theorem maxLatency_attained (samples : Array Nat) (h : samples.toList ≠ []) :
    ∃ x ∈ samples.toList, maxLatency samples ≤ x := by
  -- >>> GAP g2 (mixed): name a sample that is at least the report.
  rw [maxLatency_eq_foldl]
  rcases foldl_max_cases samples.toList 0 with h0 | hm
  · rcases List.exists_mem_of_ne_nil samples.toList h with ⟨x, hx⟩
    exact ⟨x, hx, by omega⟩
  · exact ⟨_, hm, Nat.le_refl _⟩
  -- <<< GAP g2

/-- The hypothesis of `maxLatency_attained` holds for a real batch. -/
theorem maxLatency_attained_witness :
    ∃ x ∈ (#[120, 340, 95] : Array Nat).toList, maxLatency #[120, 340, 95] ≤ x := by
  apply maxLatency_attained
  -- >>> GAP g3 (mixed): show that this batch is not empty.
  simp
  -- <<< GAP g3

end MaxLatency
