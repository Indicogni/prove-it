-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LengthSteps
`length [10, 20, 30]`, one rewriting step at a time. Each `example` says that one frame and the next
compute to the same value. Which rule of `length` does each step use, and what stops the chain?
And does `rfl` notice a frame that skips steps, or one that is no step at all?
-/
namespace LengthSteps

/-- The number of elements of a list: none in `[]`, and one more than the tail in `x :: rest`. -/
def length (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | _ :: rest => length rest + 1

example : length [10, 20, 30] = length [20, 30] + 1 := rfl
example : length [20, 30] + 1 = (length [30] + 1) + 1 := rfl
example : (length [30] + 1) + 1 = ((length [] + 1) + 1) + 1 := rfl
example : ((length [] + 1) + 1) + 1 = ((0 + 1) + 1) + 1 := rfl
example : ((0 + 1) + 1) + 1 = 3 := rfl

/-! `rfl` checks that both sides compute to the same value. It does not check that the right side is
one rewriting step away from the left. Both lines below are accepted: the first skips three frames,
and the second is no step of `length` at all, only another list of the same length. -/

example : length [10, 20, 30] = ((0 + 1) + 1) + 1 := rfl
example : length [10, 20, 30] = length [7, 8, 9] := rfl

/-- Join two lists: the elements of `xs`, then the elements of `ys`. -/
def append (xs ys : List Nat) : List Nat :=
  match xs with
  | [] => ys
  | x :: rest => x :: append rest ys

example : append [1, 2] [3] = 1 :: append [2] [3] := rfl
example : 1 :: append [2] [3] = 1 :: 2 :: append [] [3] := rfl
example : 1 :: 2 :: append [] [3] = [1, 2, 3] := rfl

#eval length [10, 20, 30] -- @at lengthValue
#eval append [1, 2] [3] -- @at appendValue

end LengthSteps
