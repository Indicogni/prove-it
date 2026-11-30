-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorFork
The math half of lesson 05-02's two-handed pair, "the divisor fork": if `a` divides `b` or `a`
divides `c`, and both `b` and `c` divide `d`, then `a` divides `d`. Two routes, one conclusion;
each case is closed by `Nat.dvd_trans`. It uses only core `Nat` divisibility.
-/
namespace DivisorFork

/-- Whichever of `b` and `c` the number `a` divides, the chain reaches `d`. -/
theorem dvd_of_dvd_or (a b c d : Nat) (h : a ∣ b ∨ a ∣ c) (hb : b ∣ d) (hc : c ∣ d) :
    a ∣ d := by
  rcases h with hab | hac -- @at f1 -- @safe
  · exact Nat.dvd_trans hab hb -- @at f2 -- @safe
  · exact Nat.dvd_trans hac hc -- @at f3 -- @safe

end DivisorFork
