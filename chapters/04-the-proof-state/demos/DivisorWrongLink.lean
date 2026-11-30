-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorWrongLink
Lesson 04-06. A chain of divisors from `a` to `d` through `b` and `c`; the context also knows that
`a` divides `e`. A teammate's proof first picks a middle number, then builds a fact forward and
hands it over. Lean underlines the last line. Which line holds the mistake?
-/
namespace DivisorWrongLink

theorem dvd_chain (a b c d e : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) (hae : a ∣ e) :
    a ∣ d := by
  apply Nat.dvd_trans hae -- @at k1 -- @choice
  have hbd : b ∣ d := Nat.dvd_trans hbc hcd -- @at k2 -- @safe
  exact hbd -- @at k3 -- @safe

end DivisorWrongLink
