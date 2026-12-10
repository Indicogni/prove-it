-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HiddenSorry
Lesson 43-05: a tactic macro with a helpful name, `finish`, whose expansion is `sorry`, used to
"prove" a false statement. What Lean says while reading the theorem, and what `#print axioms`
lists. Outputs pinned with `#guard_msgs`.
-/
namespace HiddenSorry

/-- `finish` stands for `sorry`. -/
macro "finish" : tactic => `(tactic| sorry)

/-- warning: declaration uses `sorry` -/
#guard_msgs in
theorem two_eq_three : 2 = 3 := by finish

/-- info: 'HiddenSorry.two_eq_three' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms two_eq_three

end HiddenSorry
