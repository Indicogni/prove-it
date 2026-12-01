-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoPrinters
Two classes turn a value into text: `Repr` and `ToString`. What does each print for the same
vectors, which one can `deriving` write, and which one must you write yourself?
-/
namespace TwoPrinters

/-- A vector in the plane with integer coordinates, with a derived `Repr` printer. -/
structure Vec2 where
  x : Int
  y : Int
  deriving Repr

/-- One step right, two steps up. -/
def v : Vec2 := ⟨1, 2⟩

/-- Three steps right, five steps down. -/
def w : Vec2 := ⟨3, -5⟩

/-- A printer for people: the two coordinates in round brackets. -/
instance : ToString Vec2 := ⟨fun a => "(" ++ toString a.x ++ ", " ++ toString a.y ++ ")"⟩

/-- info: { x := 3, y := -5 } -/
#guard_msgs in
#eval w

/-- info: "(3, -5)" -/
#guard_msgs in
#eval toString w

/-- info: [{ x := 1, y := 2 }, { x := 3, y := -5 }] -/
#guard_msgs in
#eval [v, w]

/-- info: "[(1, 2), (3, -5)]" -/
#guard_msgs in
#eval toString [v, w]

/-- The same two fields, with no `deriving` clause. -/
structure Point where
  x : Int
  y : Int

/-- error: No deriving handlers have been implemented for class `ToString` -/
#guard_msgs in
deriving instance ToString for Point

/-- A printer for people, written by hand. -/
instance : ToString Point := ⟨fun p => "(" ++ toString p.x ++ ", " ++ toString p.y ++ ")"⟩

/-- info: [(1, 2)] -/
#guard_msgs in
#eval [(⟨1, 2⟩ : Point)]

end TwoPrinters
