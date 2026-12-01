-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ArrayReads
Warm-up 09-06-ex1. An `Array` numbers its elements from 0. `a[i]?` gives `some` of the element at
index `i`, or `none` when `i` is out of range; `a[i]!` gives the element, or the default value
after a panic. The first fact is proved for you. Each other fact is about one closed array, so
Lean can compute both sides.
-/
namespace ArrayReads

/-- Index 1 is in range: `?` wraps the element in `some`. -/
theorem get_some : (#[10, 20, 30] : Array Nat)[1]? = some 20 := by
  rfl

/-- Index 5 is out of range. -/
-- >>> GAP g1 (warm-up): the same move as `get_some`, for an index out of range.
theorem get_none : (#[10, 20, 30] : Array Nat)[5]? = none := by
  sorry -- GAP
-- <<< GAP g1

/-- With `!` and an index in range, the element itself comes back, with no `some` around it. -/
-- >>> GAP g2 (warm-up): compute both sides.
theorem get_bang : (#[10, 20, 30] : Array Nat)[1]! = 20 := by
  sorry -- GAP
-- <<< GAP g2

/-- `push` adds one element at the end. -/
-- >>> GAP g3 (warm-up): compute the size of the new array.
theorem push_size : (#[3, 1, 2].push 0).size = 4 := by
  sorry -- GAP
-- <<< GAP g3

/-- `toList` keeps the order, the pushed element last. -/
-- >>> GAP g4 (warm-up): compute the list.
theorem push_toList : (#[3, 1, 2].push 0).toList = [3, 1, 2, 0] := by
  sorry -- GAP
-- <<< GAP g4

end ArrayReads
