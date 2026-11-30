-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SignSplit
The math half of lesson 05-03's two-handed pair, "the sign split". Every integer is negative,
zero or positive: the core lemma `Int.lt_trichotomy x 0` says so, and `rcases` splits it. This one
is not zero, so it is negative or positive. `x ≠ 0` unfolds to `¬(x = 0)`, an arrow into `False`,
so the zero case closes with `absurd`. Nothing here is about rationals or reals.
-/
namespace SignSplit

/-- A nonzero integer is negative or positive. -/
theorem neg_or_pos_of_ne_zero (x : Int) (hne : x ≠ 0) : x < 0 ∨ 0 < x := by
  rcases Int.lt_trichotomy x 0 with hneg | hzero | hpos -- @at s1 -- @safe
  · left -- @at s2 -- @choice
    exact hneg -- @at s3 -- @safe
  · exact absurd hzero hne -- @at s4 -- @safe
  · right -- @at s5 -- @choice
    exact hpos -- @at s6 -- @safe

end SignSplit
