-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# ParseAtTheBoundary
Lesson 40-05. Readings arrive from outside as a plain `List Nat`, of any length. `Vec.ofList` turns
any list into a vector whose length is the list's own length. `parseBatch n` checks the length once,
at the boundary, and returns a batch of exactly `n` readings, or `none`. Read-only: `if h :` is
taught in lesson 21-01, which the mathematics path does not take.
-/
namespace ParseAtTheBoundary

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- Any list, as a vector whose length is the list's length. -/
def Vec.ofList {α : Type} : (xs : List α) → Vec α xs.length
  | [] => Vec.nil
  | a :: as => Vec.cons a (Vec.ofList as)

/-- A batch of exactly `n` readings from data that arrives as a list, or `none`. The length is
checked here, once; code that receives the batch never checks it again. -/
def parseBatch {α : Type} (n : Nat) (xs : List α) : Option (Vec α n) :=
  if h : xs.length = n then some (cast (congrArg (Vec α) h) (Vec.ofList xs)) else none

/-- info: some [5, 7, 9] -/
#guard_msgs in
#eval (parseBatch 3 [5, 7, 9]).map Vec.toList

/-- info: none -/
#guard_msgs in
#eval (parseBatch 3 [5, 7]).map Vec.toList

end ParseAtTheBoundary
