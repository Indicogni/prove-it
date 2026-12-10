-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RotateWithSnoc
Lesson 40-05. Rotate a vector left, one place at a time: the first value moves to the end with
`snoc`. Read the types `#check` prints. Does the rotation by `k` places keep the length `n` in its
type, and did any line of the file prove it?
-/
namespace RotateWithSnoc

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Put `b` at the end: one value more. -/
def Vec.snoc {α : Type} {n : Nat} : Vec α n → α → Vec α (n + 1)
  | nil, b => cons b nil
  | cons a xs, b => cons a (xs.snoc b)

/-- One place: the first value moves to the end. -/
def Vec.rotateOne {α : Type} {n : Nat} : Vec α n → Vec α n
  | nil => nil
  | cons a xs => xs.snoc a

/-- `k` places, one at a time. -/
def Vec.rotateBy {α : Type} {n : Nat} : Nat → Vec α n → Vec α n
  | 0, xs => xs
  | k + 1, xs => (xs.rotateOne).rotateBy k

/-- info: @Vec.rotateBy : {α : Type} → {n : Nat} → Nat → Vec α n → Vec α n -/
#guard_msgs in
#check @Vec.rotateBy

end RotateWithSnoc
