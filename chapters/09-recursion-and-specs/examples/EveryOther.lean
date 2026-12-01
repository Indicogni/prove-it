-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EveryOther
Every other number, added from `n` down: `n + (n - 2) + (n - 4) + …`, ending at `1` or `0`. The
recursive call is on `n - 2`, which is not a piece of `n` as Lean reads it. Which measure shrinks,
and under which condition?
-/
namespace EveryOther

/-- Two less is less, when there are at least two to take away. -/
theorem minus_two_lt (n : Nat) (h : ¬n < 2) : n - 2 < n := by
  omega -- @at d1

/-- `everyOther n` is `n + (n - 2) + (n - 4) + …`, down to `1` or `0`. -/
def everyOther (n : Nat) : Nat :=
  if n < 2 then n else n + everyOther (n - 2)
termination_by n
decreasing_by exact minus_two_lt n (by assumption) -- @at dec

#eval everyOther 9 -- @at odd9

#guard everyOther 9 == 1 + 3 + 5 + 7 + 9

end EveryOther
