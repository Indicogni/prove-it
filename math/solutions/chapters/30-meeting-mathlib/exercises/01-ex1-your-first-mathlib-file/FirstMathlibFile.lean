-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# FirstMathlibFile
Warm-up for lesson 30-01: your first proofs in a file that imports Mathlib. A model is supplied:
Mathlib's `use` gives the witness, and the goal it leaves is closed on the next line. Adapt it to
two existential statements, one about natural numbers and one about integers.
-/
namespace FirstMathlibFile

/-- A model to adapt: some natural number is greater than 3. -/
theorem exists_above_three : ∃ n : ℕ, 3 < n := by
  use 4
  decide

/-- Some natural number has its square strictly between 10 and 20. -/
theorem exists_square_between : ∃ n : ℕ, 10 < n * n ∧ n * n < 20 := by
  -- >>> GAP g1 (warm-up): give the witness with `use`, then close the goal it leaves.
  use 4
  decide
  -- <<< GAP g1

/-- Some negative integer squares to 9. -/
theorem exists_negative_root : ∃ z : ℤ, z * z = 9 ∧ z < 0 := by
  -- >>> GAP g2 (warm-up): give a negative witness with `use`, then close the goal it leaves.
  use -3
  decide
  -- <<< GAP g2

end FirstMathlibFile
