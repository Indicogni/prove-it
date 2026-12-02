-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# Doubling
Lesson 34-03's other face of pigeonhole: a map that sends different elements to different places
cannot shrink a set. Doubling sends `range n` into `range (2 * n)` without collisions. Which two
goals does the size lemma leave, and what does each ask? The theorem compares two sizes; it does
not compute either of them.
-/
namespace Doubling

/-- `range n` is no bigger than `range (2 * n)`, because doubling maps one into the other and
never sends two numbers to the same place. -/
theorem card_range_le_double (n : ℕ) :
    (Finset.range n).card ≤ (Finset.range (2 * n)).card := by
  apply Finset.card_le_card_of_injOn (fun i => 2 * i) -- @at d1
  · intro i hi -- @at d2
    simp only [Finset.coe_range, Set.mem_Iio] at hi ⊢ -- @at d3
    omega -- @at d4
  · intro i _ j _ hij -- @at d5
    simp only at hij -- @at d6
    omega -- @at d7

end Doubling
