-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SquareCuts
Rep 09: `termination_by`. A carpenter cuts a board of width `w` and height `h` into squares: as
many `h` by `h` squares as fit along the width, then the same again on the strip that is left,
which is `h` wide and `w % h` high, until nothing is left. Write the number of squares as a
recursive function. Lean cannot see on its own that the recursion stops, so you tell it what
decreases and why.
-/
namespace SquareCuts

/-- The number of squares cut from a `w` by `h` board: none when `h` is 0; otherwise `w / h`
squares, then the squares cut from the `h` by `w % h` strip that is left. -/
-- >>> GAP s1 (rep): the recursion, with `termination_by` and `decreasing_by`.
def squares (w h : Nat) : Nat :=
  if h = 0 then 0 else w / h + squares h (w % h)
termination_by h
decreasing_by exact Nat.mod_lt _ (by omega)
-- <<< GAP s1

/-- A board of height 0 gives no squares. -/
theorem squares_zero (w : Nat) : squares w 0 = 0 := by
  -- >>> GAP g1 (rep): unfold one step of `squares`; the `if` then computes.
  rw [squares]
  rfl
  -- <<< GAP g1

/-- A board at least as wide as it is high, and not flat, gives at least one square. -/
theorem squares_pos (w h : Nat) (hh : 0 < h) (hw : h ≤ w) : 0 < squares w h := by
  -- >>> GAP g2 (rep): unfold one step, split the `if`, and bound `w / h` from below.
  rw [squares]
  split
  · omega
  · have hd : 0 < w / h := Nat.div_pos hw hh
    omega
  -- <<< GAP g2

/-- `squares_pos` applies to a 13 by 5 board. -/
theorem squares_pos_witness : 0 < squares 13 5 := squares_pos 13 5 (by decide) (by decide)

end SquareCuts
