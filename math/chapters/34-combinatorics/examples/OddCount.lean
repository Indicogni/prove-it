-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# OddCount
Lesson 34-04's parity argument. Take any finite set of natural numbers. Count its odd elements,
and add up all its elements. Do the count and the sum always have the same parity? The proof
writes the count as a sum of ones and zeros, compares each one or zero with the element's
remainder mod 2, and then takes the whole sum mod 2. Before each step, say which side changes.
The theorem is about parity only: it does not say what the count or the sum is.
-/
namespace OddCount

/-- The number of odd elements of `s` and the sum of `s` leave the same remainder mod 2. -/
theorem odd_count_parity (s : Finset ℕ) :
    (s.filter (fun i => Odd i)).card % 2 = (∑ i ∈ s, i) % 2 := by
  rw [Finset.card_filter] -- @at o1
  have hv : ∀ i, (if Odd i then 1 else 0) = i % 2 := by -- @at o2
    intro i
    by_cases h : Odd i -- @at o3
    · simp only [h, ite_true] -- @at o4
      exact (Nat.odd_iff.mp h).symm -- @at o5
    · simp only [h, ite_false] -- @at o6
      exact (Nat.even_iff.mp (Nat.not_odd_iff_even.mp h)).symm -- @at o7
  simp only [hv] -- @at o8
  have hmod := Finset.sum_nat_mod s 2 (fun i => i) -- @at o9
  omega -- @at o10

end OddCount
