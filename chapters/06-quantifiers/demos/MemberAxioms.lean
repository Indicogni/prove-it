-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MemberAxioms
`decide` checks two closed facts: that 4 is a member of a list, and that 9 is above 5. Neither
mentions a variable. What does `#print axioms` report for each?
-/
namespace MemberAxioms

theorem four_member : 4 ∈ [1, 4, 9] := by decide

/-- info: 'MemberAxioms.four_member' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms four_member

theorem nine_above_five : 9 > 5 := by decide

/-- info: 'MemberAxioms.nine_above_five' does not depend on any axioms -/
#guard_msgs in
#print axioms nine_above_five

end MemberAxioms
