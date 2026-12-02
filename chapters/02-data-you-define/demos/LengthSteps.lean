-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LengthSteps
What `rfl` checks about the frames of `length [10, 20, 30]`. The first `example` is one rewriting
step: the row `_ :: rest`, once. Does `rfl` also accept a frame that skips steps, or one that is
no step of `length` at all?
-/
namespace LengthSteps

/-- The number of elements of a list: none in `[]`, and one more than the tail in `x :: rest`. -/
def length (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | _ :: rest => length rest + 1

example : length [10, 20, 30] = length [20, 30] + 1 := rfl

/-! `rfl` checks that both sides compute to the same value. It does not check that the right side is
one rewriting step away from the left. Both lines below are accepted: the first skips three frames,
and the second is no step of `length` at all, only another list of the same length. -/

example : length [10, 20, 30] = ((0 + 1) + 1) + 1 := rfl
example : length [10, 20, 30] = length [7, 8, 9] := rfl

#eval length [10, 20, 30] -- @at lengthValue

end LengthSteps
