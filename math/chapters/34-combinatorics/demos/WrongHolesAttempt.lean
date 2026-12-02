-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# WrongHolesAttempt
A teammate's attempt, for the read-the-state item of lesson 34-03. The statement is the lesson's
five numbers and four remainders. The teammate applies the pigeonhole lemma with the holes
`Finset.range 5`, closes the maps-to goal, and stops at the `sorry` in the size goal. Read the state
after each line: after which line could the size goal no longer be proved?
-/
namespace WrongHolesAttempt

theorem two_share_mod_four (a : ℕ → ℕ) :
    ∃ i ∈ Finset.range 5, ∃ j ∈ Finset.range 5, i ≠ j ∧ a i % 4 = a j % 4 := by
  apply Finset.exists_ne_map_eq_of_card_lt_of_maps_to (t := Finset.range 5) -- @at e1
  · rw [Finset.card_range] -- @at e2
    sorry
  · intro i hi -- @at e3
    simp only [Finset.coe_range, Set.mem_Iio] -- @at e4
    omega -- @at e5

end WrongHolesAttempt
