-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CancelledWalk
Lesson 25-03, math half: a walk on the integers, one step up or down at a time. Cancelling a step
up next to a step down changes the walk. Does it change where the walk ends? The file says
nothing about the positions the walk passes through on the way.
-/
namespace CancelledWalk

/-- One step: `true` is a step up (+1), `false` a step down (−1). -/
def step (b : Bool) : Int := if b then 1 else -1

/-- Where a walk that starts at 0 ends: the sum of its steps. -/
def pos : List Bool → Int
  | [] => 0
  | b :: rest => step b + pos rest

/-- Remove the first two neighbouring steps that point opposite ways, if there are any. -/
def cancel : List Bool → List Bool
  | [] => []
  | [b] => [b]
  | a :: b :: rest => if a = b then a :: cancel (b :: rest) else rest

/-- Cancelling changes the walk, never where it ends. -/
theorem pos_cancel (xs : List Bool) : pos (cancel xs) = pos xs := by
  fun_induction cancel xs <;> grind [pos, step] -- @at w1

/-- Up, up, down, up. -/
def walk : List Bool := [true, true, false, true]

#eval cancel walk -- @at cancelled
#eval (pos walk, pos (cancel walk)) -- @at ends

#guard pos (cancel walk) == pos walk

end CancelledWalk
