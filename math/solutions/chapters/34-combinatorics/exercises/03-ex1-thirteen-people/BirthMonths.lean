-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# BirthMonths
Warm-up for lesson 34-03. Thirteen people, numbered 0 to 12, and twelve months, numbered 1 to 12
as on a calendar. `month p` is the month person `p` was born in. Two of the people share a birth
month: which `Finset` holds the months, what are its size and its members, and what do the two
goals after `apply` ask? The theorem names no pair and says nothing about birthdays on the same
day.
-/
namespace BirthMonths

/-- Thirteen people, twelve months: two different people were born in the same month. -/
theorem two_share_month (month : ℕ → ℕ) (hm : ∀ p, 1 ≤ month p ∧ month p ≤ 12) :
    ∃ i ∈ Finset.range 13, ∃ j ∈ Finset.range 13, i ≠ j ∧ month i = month j := by
  -- >>> GAP g1 (warm-up): two different people share a birth month.
  apply Finset.exists_ne_map_eq_of_card_lt_of_maps_to (t := Finset.Icc 1 12)
  · rw [Nat.card_Icc, Finset.card_range]
    norm_num
  · intro p _
    rw [Finset.mem_coe, Finset.mem_Icc]
    exact hm p
  -- <<< GAP g1

/-- `two_share_month` applied to a real month function, "the person's number mod 12, plus 1": its
hypothesis can hold. -/
theorem two_share_month_witness :
    ∃ i ∈ Finset.range 13, ∃ j ∈ Finset.range 13, i ≠ j ∧ i % 12 + 1 = j % 12 + 1 :=
  two_share_month (fun p => p % 12 + 1) (fun p => ⟨Nat.le_add_left 1 _, Nat.mod_lt p (by norm_num)⟩)

end BirthMonths
