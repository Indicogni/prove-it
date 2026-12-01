-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrongWitness
To prove that some number is above 3, this proof offers the number 2 with `exists`. What is left
to prove after that line, and what does Lean report?
-/
namespace WrongWitness

theorem above_three : ∃ n : Nat, 3 < n := by
  exists 2 -- @at s1 -- @choice

end WrongWitness
