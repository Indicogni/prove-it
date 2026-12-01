-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CircleRegions
Put n points on a circle and draw every chord between them. Into how many regions do the chords
cut the disc? The counts start 1, 2, 4, 8, 16, which looks like a pattern. You prove one test
with `decide`, then find the first input where the pattern breaks.
-/
namespace CircleRegions

/-- The number of regions a disc is cut into by all the chords between `n` points on its circle,
when no three chords meet at one point inside (Moser's circle problem). It is C(n, 4) + C(n, 2) + 1:
`n * (n - 1) * (n - 2) * (n - 3) / 24` is C(n, 4), the number of ways to choose 4 of the points,
and `n * (n - 1) / 2` is C(n, 2), the number of chords. -/
def regions (n : Nat) : Nat :=
  n * (n - 1) * (n - 2) * (n - 3) / 24 + n * (n - 1) / 2 + 1

/-- The guess that the count doubles with each new point: `2 ^ (n - 1)`, read "2 to the power
n minus 1". -/
def guess (n : Nat) : Nat := 2 ^ (n - 1)

/-- The test at five points: the formula and the guess agree. -/
theorem regions_five : regions 5 = guess 5 := by
  -- >>> GAP g1 (core): a proof of this one test
  sorry -- GAP
  -- <<< GAP g1

/-- The first number of points where the formula and the guess disagree. -/
def firstFailure : Nat :=
  -- >>> GAP g2 (core): the first n where regions n and guess n differ, written as a number
  sorry -- GAP
  -- <<< GAP g2

end CircleRegions
