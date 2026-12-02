-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# IntervalCasesBounds
`interval_cases` splits a goal into one case per value of a number. First it is asked to split on
`n` with nothing known about `n`; then on `n % 4`, after a line that bounds it. What does it need,
and what does its message say when the bound is missing?
-/
namespace IntervalCasesBounds

/-- error: interval_cases failed: could not find upper bound on n -/
#guard_msgs in
theorem mod_four_cases (n : ℕ) : n % 4 = 0 ∨ n % 4 = 1 ∨ n % 4 = 2 ∨ n % 4 = 3 := by
  interval_cases n

/-- info: Nat.mod_lt (x : ℕ) {y : ℕ} (hy : 0 < y) : x % y < y -/
#guard_msgs in
#check Nat.mod_lt

/-- error: interval_cases failed: could not find upper bound on n -/
#guard_msgs in
/-- The bound is on `n % 4`. Does it help a split on `n`? -/
theorem mod_four_cases_on_n (n : ℕ) : n % 4 = 0 ∨ n % 4 = 1 ∨ n % 4 = 2 ∨ n % 4 = 3 := by
  have h : n % 4 < 4 := Nat.mod_lt n (by norm_num)
  interval_cases n

/-- The same goal, with the bound `n % 4 < 4` in the context first. -/
theorem mod_four_cases' (n : ℕ) : n % 4 = 0 ∨ n % 4 = 1 ∨ n % 4 = 2 ∨ n % 4 = 3 := by
  have h : n % 4 < 4 := Nat.mod_lt n (by norm_num)
  interval_cases n % 4 <;> omega

end IntervalCasesBounds
