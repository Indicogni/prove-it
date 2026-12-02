-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# WrongWitness
Read-the-state item 30-01-st: a teammate's proof that some natural number lies strictly between
3 and 10. The last line fails. Put the cursor at the end of each line and read the goal: after
which line could no tactic finish the proof any more?
-/
namespace WrongWitness

theorem between_three_and_ten : ∃ n : ℕ, 3 < n ∧ n < 10 := by
  use 3 -- @at w1
  decide -- @at w2

end WrongWitness
