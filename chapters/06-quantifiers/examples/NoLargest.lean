-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoLargest
Statement B of the chapter hook says that some natural number is greater than every natural
number. Here it is refuted: assume the box, open it, and use what it says about its own number.
A second refutation opens a box that claims a natural number below zero.
-/
namespace NoLargest

/-- No natural number is greater than every natural number. What does the opened box hand you,
and which number will you give to the `∀` inside it? -/
theorem no_largest : ¬ ∃ m : Nat, ∀ n, m > n := by
  rintro ⟨m, hm⟩ -- @at s1 -- @safe
  exact Nat.lt_irrefl m (hm m) -- @at s2 -- @safe

/-- No natural number is below zero. What do you know about the number in this box? -/
theorem nothing_below_zero : ¬ ∃ n : Nat, n < 0 := by
  rintro ⟨n, hn⟩ -- @at s3 -- @safe
  exact Nat.not_lt_zero n hn -- @at s4 -- @safe

end NoLargest
