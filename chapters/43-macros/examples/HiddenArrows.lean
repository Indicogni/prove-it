-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HiddenArrows
Lesson 43-01: a statement with a bounded quantifier and `≠`, proved one `intro` at a time, with an
anchor after each step. Read the goal at each anchor: how many arrows did the text hide? The file
says nothing about numbers other than `Nat`.
-/
namespace HiddenArrows

/-- No number above three is three. -/
theorem above_three_ne : ∀ n > 3, n ≠ 3 := by
  intro n -- @at h1
  intro hn -- @at h2
  intro heq -- @at h3
  omega

end HiddenArrows
