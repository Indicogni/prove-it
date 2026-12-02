-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# FiveNumbers
Lesson 34-03's worked proof: five natural numbers `a 0`, …, `a 4`, and only four remainders mod 4
to land on. The pigeonhole lemma does the counting; you choose the holes. Before each step,
predict the goals it leaves. The theorem says two of the numbers share a remainder; it does not
say which two.
-/
namespace FiveNumbers

/-- Among `a 0`, `a 1`, `a 2`, `a 3` and `a 4`, two different positions have the same remainder
mod 4. -/
theorem two_share_mod_four (a : ℕ → ℕ) :
    ∃ i ∈ Finset.range 5, ∃ j ∈ Finset.range 5, i ≠ j ∧ a i % 4 = a j % 4 := by
  apply Finset.exists_ne_map_eq_of_card_lt_of_maps_to (t := Finset.range 4) -- @at a1
  · rw [Finset.card_range, Finset.card_range] -- @at a2
    norm_num -- @at a3
  · intro i hi -- @at a4
    rw [Finset.mem_coe, Finset.mem_range] -- @at a5
    exact Nat.mod_lt (a i) (by norm_num) -- @at a6

end FiveNumbers
