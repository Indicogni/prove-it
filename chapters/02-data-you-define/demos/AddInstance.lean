-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AddInstance
`+` on a type of your own: before and after an `instance` says how to add two values. Where does
Lean look when it meets `v + w`, and what is an instance once it exists?
-/
namespace AddInstance

/-- A vector in the plane with integer coordinates. -/
structure Vec2 where
  x : Int
  y : Int
  deriving Repr, BEq

/-- One step right, two steps up. -/
def v : Vec2 := ⟨1, 2⟩

/-- Three steps right, five steps down. -/
def w : Vec2 := ⟨3, -5⟩

/--
error: failed to synthesize instance of type class
  HAdd Vec2 Vec2 ?m.4

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#eval v + w

/-- Add two vectors coordinate by coordinate. -/
instance : Add Vec2 where
  add v w := ⟨v.x + w.x, v.y + w.y⟩

/-- info: { x := 4, y := -3 } -/
#guard_msgs in
#eval v + w

/-- info: instAddVec2 -/
#guard_msgs in
#synth Add Vec2

/-- info: instAddNat -/
#guard_msgs in
#synth Add Nat

/-- info: Add.add : Nat → Nat → Nat -/
#guard_msgs in
#check (Add.add : Nat → Nat → Nat)

/-- A class of our own: types whose values have a size. -/
class Size (α : Type) where
  size : α → Nat

/-- The size of a string is its number of characters. -/
instance : Size String where
  size s := s.length

/-- The size of a vector is the sum of its coordinates' distances from zero. -/
instance : Size Vec2 where
  size v := v.x.natAbs + v.y.natAbs

/-- info: 5 -/
#guard_msgs in
#eval Size.size "hello"

/-- info: 7 -/
#guard_msgs in
#eval Size.size (⟨3, -4⟩ : Vec2)

/-- info: @Size.size : {α : Type} → [self : Size α] → α → Nat -/
#guard_msgs in
#check @Size.size

end AddInstance
