-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# KeepTheRemainder
Lesson 40-02. Readings from even slots go to the left side of the rack, the others to the right.
`side_right` says a reading sent right came from an odd slot. The proof splits on the remainder
`k % 2`, an expression, and names the split with `h :`. What does each case know because of `h`?
-/
namespace KeepTheRemainder

/-- The side of the rack a reading from slot `k` goes to. -/
def side (k : Nat) : String :=
  match k % 2 with
  | 0 => "left"
  | _ => "right"

/-- A reading sent to the right came from an odd slot. -/
theorem side_right (k : Nat) (hs : side k = "right") : k % 2 = 1 := by
  unfold side at hs
  cases h : k % 2 with
  | zero =>
    simp [h] at hs -- @at k1
  | succ j =>
    omega -- @at k2

/-- The same proof with `rcases`: the pattern `_ | j` names the two cases of a number. -/
theorem side_right' (k : Nat) (hs : side k = "right") : k % 2 = 1 := by
  unfold side at hs
  rcases h : k % 2 with _ | j
  · simp [h] at hs
  · omega

end KeepTheRemainder
