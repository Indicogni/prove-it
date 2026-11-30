-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumSplitThree
Read-the-state item 04-03-st. A teammate proves that 3 divides 1 + 2. The statement is true: 1 + 2
is 3. They work backward with the sum rule `Nat.dvd_add`, and leave the two goals it makes open.
Read the state after each line. Can anything close those goals?
-/
namespace SumSplitThree

theorem three_dvd_sum : 3 ∣ 1 + 2 := by
  apply Nat.dvd_add -- @at t1
  · sorry -- @at t2
  · sorry -- @at t3

end SumSplitThree
