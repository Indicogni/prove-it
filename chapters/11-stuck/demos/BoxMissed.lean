-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BoxMissed
Lesson 11-02's read-the-state item: the claim `n * n < 3 * n + 10`, checked by `decide` in boxes
of three sizes, and evaluated at one input. Which boxes pass, what does a failing box report,
and where is the first input that breaks the claim?
-/
namespace BoxMissed

/--
error: Tactic `decide` proved that the proposition
  ∀ (n : Nat), n < 10 → n * n < 3 * n + 10
is false
-/
#guard_msgs in
/-- The claim, for every `n` below 10. -/
theorem sq_lt_below_ten : ∀ n < 10, n * n < 3 * n + 10 := by
  decide

/-- The claim, for every `n` below 5. -/
theorem sq_lt_below_five : ∀ n < 5, n * n < 3 * n + 10 := by
  decide

/--
error: Tactic `decide` proved that the proposition
  ∀ (n : Nat), n < 6 → n * n < 3 * n + 10
is false
-/
#guard_msgs in
/-- The claim, for every `n` below 6. -/
theorem sq_lt_below_six : ∀ n < 6, n * n < 3 * n + 10 := by
  decide

/-- info: (25, 25) -/
#guard_msgs in
#eval (5 * 5, 3 * 5 + 10)

end BoxMissed
