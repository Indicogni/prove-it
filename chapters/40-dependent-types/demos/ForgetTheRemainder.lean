-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ForgetTheRemainder
Lesson 40-02. The proof of `KeepTheRemainder.side_right` with one change: the split on `k % 2`
has no `h :`. The first case is left open. Which facts can `omega` use in the second case?
-/
namespace ForgetTheRemainder

/-- The side of the rack a reading from slot `k` goes to. -/
def side (k : Nat) : String :=
  match k % 2 with
  | 0 => "left"
  | _ => "right"

/-- A reading sent to the right came from an odd slot. -/
theorem side_right (k : Nat) (hs : side k = "right") : k % 2 = 1 := by
  unfold side at hs
  cases k % 2 with
  | zero =>
    sorry -- @at f1
  | succ j =>
    omega -- @at f2

end ForgetTheRemainder
