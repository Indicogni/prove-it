-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Int.Notation
import Mathlib.Tactic.NormNum

/-!
# GapThenCast
Lesson 31-01, IN YOUR EDITOR: a range length computed in ℕ and then cast to an integer, stated
twice. What does the Infoview show as the goal before `decide` runs, once with the type of every
numeral printed and once as Lean prints it by default?
-/
namespace GapThenCast

set_option pp.numericTypes true in
/-- The range length from 8 down to 3, computed in ℕ, then cast to an integer. -/
theorem gap_then_cast_typed : ((3 - 8 : ℕ) : ℤ) = 0 := by
  decide -- @at s1

/-- The same statement, after the option's scope has ended. -/
theorem gap_then_cast : ((3 - 8 : ℕ) : ℤ) = 0 := by
  decide -- @at s2

end GapThenCast
