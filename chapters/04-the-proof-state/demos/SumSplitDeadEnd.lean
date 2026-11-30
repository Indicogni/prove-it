-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumSplitDeadEnd
Lesson 04-03. The goal `2 ∣ 1 + 1` is true: 1 + 1 is 2, and 2 divides 2. The proof works backward
with the sum rule `Nat.dvd_add`, which turns "a divides b + c" into "a divides b" and "a divides c".
Look at the goals it leaves. Can anything close them?
-/
namespace SumSplitDeadEnd

theorem two_dvd_one_add_one : 2 ∣ 1 + 1 := by
  apply Nat.dvd_add -- @at s1 -- @choice
  · sorry
  · sorry

end SumSplitDeadEnd
