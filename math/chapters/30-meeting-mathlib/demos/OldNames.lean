-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# OldNames
Lesson 30-01 (version smells) and 30-03: names that circulate in older posts and in some
assistants' answers, checked against this course's Mathlib. Which ones does this pin know, and
under which name does it state the fact now?
-/
namespace OldNames

/-- error: Unknown identifier `lt_div_iff` -/
#guard_msgs in
#check lt_div_iff

/-- error: Unknown identifier `div_le_div_of_le` -/
#guard_msgs in
#check div_le_div_of_le

/-- error: Unknown identifier `pow_le_pow_left` -/
#guard_msgs in
#check pow_le_pow_left

/--
info: pow_le_pow_left₀.{u_2} {M₀ : Type u_2} [MonoidWithZero M₀] [Preorder M₀] {a b : M₀} [PosMulMono M₀]
  [MulPosMono M₀] (ha : 0 ≤ a) (hab : a ≤ b) (n : ℕ) : a ^ n ≤ b ^ n
-/
#guard_msgs (whitespace := lax) in
#check pow_le_pow_left₀

end OldNames
