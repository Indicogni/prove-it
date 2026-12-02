-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# LastDigitResidues
Lesson 33-04's second route to "no square ends in 7". First the claim about the ten elements of
`ZMod 10`; then the same claim about every natural number, moved across with the cast lemma. Which
direction of the cast lemma does the proof use, and what does `push_cast` make of the fact it
gives?
-/
namespace LastDigitResidues

/-- In `ZMod 10`, no square is 7. -/
theorem sq_zmod_ten_ne_seven : ∀ x : ZMod 10, x ^ 2 ≠ 7 := by
  decide -- @at r1

/-- No square ends in 7, by way of `ZMod 10`. -/
theorem sq_last_digit_ne_seven (n : ℕ) : n ^ 2 % 10 ≠ 7 := by
  intro h -- @at r2
  have h7 := (ZMod.natCast_eq_natCast_iff' _ 7 10).mpr h -- @at r3
  push_cast at h7 -- @at r4
  exact sq_zmod_ten_ne_seven n h7 -- @at r5

end LastDigitResidues
