-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# PairsTwoWays
Lesson 34-04's worked double count. Take the subsets `A` of `Finset.range n` and the elements `x`
of `A`, and count the pairs `(x, A)` two ways: subset by subset, adding the sizes, and element by
element, adding how many subsets contain each one. Why must the two totals agree, for every `n`?
Before each step, predict which side changes and what it becomes. The theorem compares two
counts; it does not say what either of them is.
-/
namespace PairsTwoWays

/-- The pairs `(x, A)` with `x ∈ A ⊆ Finset.range n`, counted by subsets and counted by
elements. -/
theorem pairs_counted_two_ways (n : ℕ) :
    ∑ A ∈ (Finset.range n).powerset, A.card =
      ∑ x ∈ Finset.range n, ((Finset.range n).powerset.filter (fun A => x ∈ A)).card := by
  simp only [Finset.card_filter] -- @at q1
  rw [Finset.sum_comm] -- @at q2
  apply Finset.sum_congr rfl -- @at q3
  intro A hA -- @at q4
  rw [Finset.mem_powerset] at hA -- @at q5
  rw [Finset.sum_ite_mem] -- @at q6
  rw [Finset.inter_eq_right.mpr hA] -- @at q7
  rw [← Finset.card_eq_sum_ones] -- @at q8

end PairsTwoWays
