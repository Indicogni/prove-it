-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ZipSameLength
Lesson 40-01. `Vec.zip` pairs two batches reading by reading. Its type asks for two vectors of the
same length `n`. What does Lean say when the two batches have different lengths?
-/
namespace ZipSameLength

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Pair two batches of the same length, reading by reading. -/
def Vec.zip {α β : Type} : {n : Nat} → Vec α n → Vec β n → Vec (α × β) n
  | _, nil, nil => nil
  | _, cons a xs, cons b ys => cons (a, b) (xs.zip ys)

/-- info: @Vec.zip : {α β : Type} → {n : Nat} → Vec α n → Vec β n → Vec (α × β) n -/
#guard_msgs in
#check @Vec.zip

/-- Two readings from one sensor. -/
def left : Vec Nat 2 := Vec.cons 1 (Vec.cons 2 Vec.nil)

/-- One reading from another. -/
def right : Vec Nat 1 := Vec.cons 9 Vec.nil

#check left.zip right

end ZipSameLength
