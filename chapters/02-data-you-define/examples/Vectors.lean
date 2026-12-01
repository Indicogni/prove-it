-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Vectors
`+` for a type of your own. One `instance` line tells Lean how to add two vectors. What does
`v + w` print after it, and which instance does `#synth` name? At the end, a `double` written once
for every type that has `+`: which types does it accept, and which does it refuse?
-/
namespace Vectors

/-- A vector in the plane with integer coordinates: `x` steps right and `y` steps up. -/
structure Vec2 where
  x : Int
  y : Int
  deriving Repr, BEq

/-- One step right, two steps up. -/
def v : Vec2 := ⟨1, 2⟩

/-- Three steps right, five steps down. -/
def w : Vec2 := ⟨3, -5⟩

/-- How to add two vectors: add the `x` coordinates, and add the `y` coordinates. -/
instance : Add Vec2 where
  add a b := ⟨a.x + b.x, a.y + b.y⟩

#eval v + w -- @at sum
#eval w + v -- @at sumSwapped
#eval v + v + v -- @at threeV
#eval v + w == ⟨4, -3⟩ -- @at sumCheck

-- Which instance did Lean find for `Add Vec2`?
/-- info: instAddVec2 -/
#guard_msgs in
#synth Add Vec2

-- `v + w` is notation for `HAdd.hAdd v w`. Which instance gives `HAdd Vec2 Vec2 Vec2`?
/-- info: instHAdd -/
#guard_msgs in
#synth HAdd Vec2 Vec2 Vec2

/-- Add a value to itself, for any type `α` that has `+`. -/
def double {α : Type} [Add α] (a : α) : α := a + a

/-- info: @double : {α : Type} → [Add α] → α → α -/
#guard_msgs in
#check @double

#eval double v -- @at doubleV
#eval double 21 -- @at doubleNat

-- A type with no `Add` instance: what does Lean say?
/--
error: failed to synthesize instance of type class
  Add String

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#eval double "ab"

end Vectors
