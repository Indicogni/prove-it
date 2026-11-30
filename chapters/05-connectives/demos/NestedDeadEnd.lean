-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NestedDeadEnd
The step list for read-the-state item 05-02-st. The sign split: an integer is negative, zero or
positive, and the goal lists the same three cases in the opposite order. `a ∨ b ∨ c` means
`a ∨ (b ∨ c)`, so reaching the last case takes two choices. In the negative case the proof
picks `right` and then `left`, which asks for `x = 0` while knowing `x < 0` (anchor `n3`).
-/
namespace NestedDeadEnd

theorem sign_reverse (x : Int) (h : x < 0 ∨ x = 0 ∨ 0 < x) : 0 < x ∨ x = 0 ∨ x < 0 := by
  rcases h with hneg | hzero | hpos -- @at n1 -- @safe
  · right -- @at n2 -- @choice
    left -- @at n3 -- @choice
    sorry
  · right -- @at n4 -- @choice
    left -- @at n5 -- @choice
    exact hzero -- @at n6 -- @safe
  · left -- @at n7 -- @choice
    exact hpos -- @at n8 -- @safe

end NestedDeadEnd
