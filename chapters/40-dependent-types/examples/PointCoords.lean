-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PointCoords
Lesson 40-01, math lens. A point of `Nat` to the power `n` (n coordinates, each a natural number)
as a vector of length `n`. Scaling a point keeps its dimension; joining the coordinates of a point
with two coordinates and a point with three gives a point with five. Which dimension does `#check`
print for each? Nothing here is about real coordinates or geometry.
-/
namespace PointCoords

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the coordinates, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- Apply `f` to every coordinate. -/
def Vec.map {α β : Type} (f : α → β) {n : Nat} : Vec α n → Vec β n
  | nil => nil
  | cons a xs => cons (f a) (xs.map f)

/-- The coordinates of `xs`, then those of `ys`. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- The point (3, 1) in the plane. -/
def p : Vec Nat 2 := Vec.cons 3 (Vec.cons 1 Vec.nil)

/-- The point (4, 1, 5) in space. -/
def q : Vec Nat 3 := Vec.cons 4 (Vec.cons 1 (Vec.cons 5 Vec.nil))

/-- info: Vec.map (fun x => 2 * x) p : Vec Nat 2 -/
#guard_msgs in
#check p.map (fun x => 2 * x)

/-- info: p.append q : Vec Nat (3 + 2) -/
#guard_msgs in
#check p.append q

#eval (p.map (fun x => 2 * x)).toList -- @at scaled

#eval (p.append q).toList -- @at joined

end PointCoords
