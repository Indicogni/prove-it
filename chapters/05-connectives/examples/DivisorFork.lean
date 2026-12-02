-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorFork
The math half of lesson 05-02's two-handed pair, "the divisor fork": if `a` divides `b` or `a`
divides `c`, and both `b` and `c` are positive, then `a` is positive. Two routes, one conclusion;
each case is closed by `Nat.pos_of_dvd_of_pos`. It uses only core `Nat` divisibility.
-/
namespace DivisorFork

/-- Whichever of `b` and `c` the number `a` divides, `a` is positive. -/
theorem pos_of_dvd_or (a b c : Nat) (h : a ∣ b ∨ a ∣ c) (hb : 0 < b) (hc : 0 < c) :
    0 < a := by
  rcases h with hab | hac -- @at f1 -- @safe
  · exact Nat.pos_of_dvd_of_pos hab hb -- @at f2 -- @safe
  · exact Nat.pos_of_dvd_of_pos hac hc -- @at f3 -- @safe

end DivisorFork
