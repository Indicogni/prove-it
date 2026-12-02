-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# MapsToCoercion
Lesson 34-03's error: five numbers, four remainders mod 4, and the pigeonhole lemma applied with
the holes `Finset.range 4`. The size goal closes. In the second goal, a rewrite by
`Finset.mem_range` looks as if it fits. Does it? The sidecar `MapsToCoercion.check.toml` records
the outcome.
-/
namespace MapsToCoercion

theorem two_share_mod_four (a : ℕ → ℕ) :
    ∃ i ∈ Finset.range 5, ∃ j ∈ Finset.range 5, i ≠ j ∧ a i % 4 = a j % 4 := by
  apply Finset.exists_ne_map_eq_of_card_lt_of_maps_to (t := Finset.range 4)
  · rw [Finset.card_range, Finset.card_range]
    norm_num
  · intro i hi
    rw [Finset.mem_range]
    exact Nat.mod_lt (a i) (by norm_num)

end MapsToCoercion
