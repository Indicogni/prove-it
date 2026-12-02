-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# WrongSubsetAttempt
Read-the-state item 34-01-st, a teammate's attempt: "`Finset.range 4` has four elements and so
does `{1, 2, 3, 4}`, so the first size is at most the second. I recorded the first size, applied
the subset lemma, took an element, and now I cannot finish." Read the state after each step. After
which step could no proof finish?
-/
namespace WrongSubsetAttempt

/-- The teammate's statement: the size of `Finset.range 4` is at most the size of `{1, 2, 3, 4}`. -/
theorem range_four_le : (Finset.range 4).card ≤ ({1, 2, 3, 4} : Finset ℕ).card := by
  have h4 : (Finset.range 4).card = 4 := Finset.card_range 4 -- @at w1
  apply Finset.card_le_card -- @at w2
  intro x hx -- @at w3
  rw [Finset.mem_range] at hx -- @at w4
  sorry

end WrongSubsetAttempt
