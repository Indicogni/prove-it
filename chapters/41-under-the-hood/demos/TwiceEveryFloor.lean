-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwiceEveryFloor
Lesson 41-01: one `twice`, written once over `Sort u`, used four times. In each use, what is `α`,
and on which floor does `α` live: `Prop`, `Type` or `Type 1`?
-/
namespace TwiceEveryFloor

universe u

/-- Apply `f` two times. -/
def twice {α : Sort u} (f : α → α) (a : α) : α := f (f a)

/-- A structure that stores a type as one of its fields, and a value of that type. -/
structure Box where
  carrier : Type
  val : carrier

/-- The numbers, with the value 3. -/
def natBox : Box := ⟨Nat, 3⟩

/-- info: 5 -/
#guard_msgs in
#eval twice (fun n => n + 2) 1

/-- info: twice (fun p => ¬p) True : Prop -/
#guard_msgs in
#check twice (fun p : Prop => ¬p) True

/-- info: twice (fun h => h) rfl : 2 + 2 = 4 -/
#guard_msgs in
#check twice (fun h : 2 + 2 = 4 => h) rfl

/-- info: twice (fun b => b) natBox : Box -/
#guard_msgs in
#check twice (fun b : Box => b) natBox

end TwiceEveryFloor
