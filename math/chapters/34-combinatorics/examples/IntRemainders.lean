-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# IntRemainders
Pigeonhole with integers. Five integers `a 0` to `a 4`, possibly negative, and their remainders
mod 4. In `ℤ`, `a i % 4` is one of 0, 1, 2 and 3 for every `a i`, negative ones included. The
remainders are integers, but `Finset.range 4` holds natural numbers: how do the pigeons get into
those holes? The theorem names no pair.
-/
namespace IntRemainders

/-- Among five integers, two different positions hold numbers with the same remainder mod 4. -/
theorem five_ints_share_mod_four (a : ℕ → ℤ) :
    ∃ i ∈ Finset.range 5, ∃ j ∈ Finset.range 5, i ≠ j ∧ a i % 4 = a j % 4 := by
  have hc : (Finset.range 4).card < (Finset.range 5).card := by
    rw [Finset.card_range, Finset.card_range]
    norm_num
  have hm : Set.MapsTo (fun i => (a i % 4).toNat) (Finset.range 5 : Set ℕ)
      (Finset.range 4 : Set ℕ) := by
    intro i _
    simp only [Finset.coe_range, Set.mem_Iio] -- @at z3
    have h4 := Int.emod_lt_of_pos (a i) (by norm_num : (0 : ℤ) < 4)
    omega
  obtain ⟨i, hi, j, hj, hne, h⟩ := Finset.exists_ne_map_eq_of_card_lt_of_maps_to hc hm -- @at z5
  refine ⟨i, hi, j, hj, hne, ?_⟩ -- @at z6
  have hi0 := Int.emod_nonneg (a i) (by norm_num : (4 : ℤ) ≠ 0)
  have hj0 := Int.emod_nonneg (a j) (by norm_num : (4 : ℤ) ≠ 0) -- @at z7
  omega

end IntRemainders
