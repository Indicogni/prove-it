-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# BetweenThreeAndTen
Read-the-state item 30-01-st. `demos/WrongWitness.lean` holds a teammate's proof that some natural
number lies strictly between 3 and 10; its last line fails. The statement is true. Read their
states, then prove it here.
-/
namespace BetweenThreeAndTen

/-- Some natural number lies strictly between 3 and 10. -/
theorem between_three_and_ten : ∃ n : ℕ, 3 < n ∧ n < 10 := by
  -- >>> GAP g1 (read-state): give a witness that keeps the goal true, then close what `use` leaves.
  use 4
  decide
  -- <<< GAP g1

end BetweenThreeAndTen
