-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# UnexpectedSyntax
Lesson 43-03: a tactic `pick n` declared for any numeral, with a rule written only for `pick 1`,
then used as `pick 2`. Output pinned with `#guard_msgs`.
-/
namespace UnexpectedSyntax

syntax "pick " num : tactic

macro_rules
  | `(tactic| pick 1) => `(tactic| rfl)

theorem two_eq_two : 2 = 2 := by pick 1

/--
error: Unexpected syntax
  pick 2
-/
#guard_msgs in
theorem three_eq_three : 3 = 3 := by pick 2

end UnexpectedSyntax
