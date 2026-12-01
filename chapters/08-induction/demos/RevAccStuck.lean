-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RevAccStuck
The fast reverse, `revAcc`, moves each element onto an accumulator. The claim relates it to the
plain `reverse`. The induction on `xs` keeps `acc` fixed. Look at the hypothesis and the goal at
the stuck step: do they talk about the same accumulator? The `sorry` marks where the proof
cannot go on; the generated state at `stuck` is the picture.
-/
namespace RevAccStuck

/-- Join two lists: the elements of the first, then the elements of the second. -/
def append {α : Type} : List α → List α → List α
  | [], ys => ys
  | x :: rest, ys => x :: append rest ys

/-- Reverse a list: reverse the rest, then put the first element at the end. -/
def reverse {α : Type} : List α → List α
  | [] => []
  | x :: rest => append (reverse rest) [x]

/-- Reverse with an accumulator: move each element onto the front of `acc`. -/
def revAcc {α : Type} : List α → List α → List α
  | [], acc => acc
  | x :: rest, acc => revAcc rest (x :: acc)

theorem revAcc_eq {α : Type} (xs acc : List α) :
    revAcc xs acc = append (reverse xs) acc := by
  induction xs with -- @at s1 -- @safe
  | nil => rfl -- @at s2 -- @safe
  | cons x rest ih =>
    rw [revAcc, reverse] -- @at stuck -- @safe
    sorry

end RevAccStuck
