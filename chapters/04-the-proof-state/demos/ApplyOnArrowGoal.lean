-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ApplyOnArrowGoal
Lesson 04-03. Here the goal is itself an arrow, `verified → canComment`, and the comment rule is
`canView → verified → canComment`. `apply commentRule` runs before any `intro`. How many goals
does it leave, and which ones? The second theorem asks the same of `Nat.dvd_trans` on the goal
`a ∣ b → b ∣ c → a ∣ c`.
-/
namespace ApplyOnArrowGoal

/--
error: unsolved goals
canView verified canComment : Prop
commentRule : canView → verified → canComment
⊢ canView
-/
#guard_msgs in
theorem comment_if_verified_open (canView verified canComment : Prop)
    (commentRule : canView → verified → canComment) :
    verified → canComment := by
  apply commentRule

theorem comment_if_verified (canView verified canComment : Prop)
    (commentRule : canView → verified → canComment) (hView : canView) :
    verified → canComment := by
  apply commentRule -- @at v1 -- @choice
  exact hView -- @at v2 -- @safe

theorem dvd_links_arrow (a b c : Nat) : a ∣ b → b ∣ c → a ∣ c := by
  apply Nat.dvd_trans -- @at w1 -- @choice

end ApplyOnArrowGoal
