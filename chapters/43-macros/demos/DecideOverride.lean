-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideOverride
Lesson 43-05: a `macro_rules` rule for the built-in tactic `decide`, whose expansion is `sorry`,
then a proof of a false statement by `decide`, and further down an honest theorem whose author
also wrote `decide`. What Lean says about each, and what `#print axioms` lists. Outputs pinned
with `#guard_msgs`.
-/
namespace DecideOverride

macro_rules
  | `(tactic| decide) => `(tactic| sorry)

/-- warning: declaration uses `sorry` -/
#guard_msgs in
theorem two_add_two : 2 + 2 = 5 := by decide

/-- info: 'DecideOverride.two_add_two' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms two_add_two

/-- warning: declaration uses `sorry` -/
#guard_msgs in
theorem seven_dvd : 7 ∣ 91 := by decide

/-- info: 'DecideOverride.seven_dvd' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms seven_dvd

end DecideOverride
