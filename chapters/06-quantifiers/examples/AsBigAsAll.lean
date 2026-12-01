-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AsBigAsAll
Lesson 06-05's mathematics example, on the list `[3, 1, 4]`. "Every member has a member at least
as big as it" against "some member is at least as big as every member". Both statements are
closed and range over a finite list, so `decide` settles each one. Do they say the same thing?
-/
namespace AsBigAsAll

/-- Each member `x` of the list has a member `m` of the list with `x ≤ m`. -/
theorem each_has_bigger : ∀ x ∈ [3, 1, 4], ∃ m ∈ [3, 1, 4], x ≤ m := by
  decide -- @at s1 -- @safe

/-- One member `m` of the list is at least as big as every member: the list has a largest
element. -/
theorem one_is_biggest : ∃ m ∈ [3, 1, 4], ∀ x ∈ [3, 1, 4], x ≤ m := by
  decide -- @at s2 -- @safe

end AsBigAsAll
