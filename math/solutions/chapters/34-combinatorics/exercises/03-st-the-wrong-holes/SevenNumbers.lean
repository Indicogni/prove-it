-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SevenNumbers
Read-the-state item for lesson 34-03. `demos/WrongHolesAttempt.lean` applies the pigeonhole lemma
with holes that make one goal false. Here you prove a statement of the same shape with seven
numbers and their remainders mod 6, choosing the holes yourself. It says nothing about which two
numbers share a remainder.
-/
namespace SevenNumbers

/-- Among `a 0`, …, `a 6`, two different positions have the same remainder mod 6. -/
theorem two_share_mod_six (a : ℕ → ℕ) :
    ∃ i ∈ Finset.range 7, ∃ j ∈ Finset.range 7, i ≠ j ∧ a i % 6 = a j % 6 := by
  -- >>> GAP g1 (read-state): choose the holes, then close the two goals that apply leaves.
  apply Finset.exists_ne_map_eq_of_card_lt_of_maps_to (t := Finset.range 6)
  · rw [Finset.card_range, Finset.card_range]
    norm_num
  · intro i _
    simp only [Finset.coe_range, Set.mem_Iio]
    omega
  -- <<< GAP g1

end SevenNumbers
