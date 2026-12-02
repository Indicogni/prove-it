-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.IntervalCases
/-!
# CubesModNine
Read-the-state item 33-04-st. `demos/MissingBoundAttempt.lean` holds a teammate's proof that every
cube leaves remainder 0, 1 or 8 on division by 9; it stops at an error. Their first two lines are
supplied here unchanged. Finish the proof. Natural numbers only.
-/
namespace CubesModNine

/-- The cube of every natural number leaves remainder 0, 1 or 8 on division by 9. -/
theorem cube_mod_nine (n : ℕ) : n ^ 3 % 9 = 0 ∨ n ^ 3 % 9 = 1 ∨ n ^ 3 % 9 = 8 := by
  have hp : n ^ 3 % 9 = (n % 9) ^ 3 % 9 := Nat.pow_mod n 3 9
  set r := n % 9 with hr
  -- >>> GAP g1 (read-state): give `interval_cases` what it was missing, then split and finish.
  have h : r < 9 := Nat.mod_lt n (by norm_num)
  interval_cases r <;> omega
  -- <<< GAP g1

end CubesModNine
