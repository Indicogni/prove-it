-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorBetween
Lesson 04-02. A divisor `d` of a positive number `n` lies between 1 and `n`: it is positive, and it
is at most `n`. That is a conjunction, `0 < d ∧ d ≤ n` (`∣` is read "divides"). After
`constructor`, which library fact closes each goal? The statement is about `Nat` only.
-/
namespace DivisorBetween

theorem divisor_between (d n : Nat) (hn : 0 < n) (hd : d ∣ n) : 0 < d ∧ d ≤ n := by
  constructor -- @at c1 -- @safe
  · exact Nat.pos_of_dvd_of_pos hd hn -- @at c2 -- @safe
  · exact Nat.le_of_dvd hn hd -- @at c3 -- @safe

end DivisorBetween
