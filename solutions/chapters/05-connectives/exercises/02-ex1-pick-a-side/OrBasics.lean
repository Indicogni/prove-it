-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OrBasics
Warm-up 05-02-ex1. A worked proof (`or_of_left`) proves a disjunction by choosing its left side;
`or_of_right` asks for the mirror image; `of_or_self` uses a disjunction whose two sides are the
same, so both cases end the same way. Only `∨` appears.
-/
namespace OrBasics

/-- Worked proof: with a proof of `p` in hand, choose the left side of `p ∨ q`. -/
theorem or_of_left (p q : Prop) (hp : p) : p ∨ q := by
  left
  exact hp

-- >>> GAP g1 (warm-up): choose the side you can prove.
theorem or_of_right (p q : Prop) (hq : q) : p ∨ q := by
  right
  exact hq
-- <<< GAP g1

/-- Using `p ∨ p` still means handling both cases, even though they look alike. -/
theorem of_or_self (p : Prop) (h : p ∨ p) : p := by
  rcases h with hp | hp
  · exact hp
  · -- the second case
    -- >>> GAP g2 (warm-up): the second case looks like the first.
    exact hp
    -- <<< GAP g2

/-- Witnesses: each theorem applied at `True` for every atom, one `decide` per hypothesis. -/
theorem or_of_left_witness : True ∨ True :=
  or_of_left True True (by decide)

theorem or_of_right_witness : True ∨ True :=
  or_of_right True True (by decide)

theorem of_or_self_witness : True :=
  of_or_self True (by decide)

end OrBasics
