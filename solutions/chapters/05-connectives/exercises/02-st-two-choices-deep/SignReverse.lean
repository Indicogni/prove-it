-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SignReverse
Read-the-state item 05-02-st. An integer is negative, zero or positive; the goal lists the same
three cases in the opposite order. `a ∨ b ∨ c` means `a ∨ (b ∨ c)`, so the hypothesis splits
into three cases at once, and reaching a side of the goal can take two choices. Read the step
list of `demos/NestedDeadEnd.lean` first. Core `Int` only; the statement is supplied.
-/
namespace SignReverse

-- >>> GAP g1 (read-state): split the hypothesis, then in each case choose the matching side of the goal; the side at the far right takes two choices.
theorem sign_reverse (x : Int) (h : x < 0 ∨ x = 0 ∨ 0 < x) : 0 < x ∨ x = 0 ∨ x < 0 := by
  rcases h with hneg | hzero | hpos
  · right
    right
    exact hneg
  · right
    left
    exact hzero
  · left
    exact hpos
-- <<< GAP g1

/-- Witness: `sign_reverse` at `x := -3`; `decide` proves the hypothesis there. -/
theorem sign_reverse_witness : 0 < (-3 : Int) ∨ (-3 : Int) = 0 ∨ (-3 : Int) < 0 :=
  sign_reverse (-3) (by decide)

end SignReverse
