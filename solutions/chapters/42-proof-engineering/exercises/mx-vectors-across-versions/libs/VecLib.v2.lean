-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# VecLib (version 2)
Version 2 of the vector library. Two changes:

* `Vec.toList_length` is renamed `Vec.length_toList`, with no alias: the old name is gone.
* `Vec.toList_map` is no longer tagged `@[simp]`. It still exists, with the same statement.
-/
namespace VecLib

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

namespace Vec

/-- The values of a vector as a list, front first. -/
def toList {α : Type} : {n : Nat} → Vec α n → List α
  | _, nil => []
  | _, cons a xs => a :: xs.toList

/-- Apply `f` to every value; the length stays `n`. -/
def map {α β : Type} (f : α → β) : {n : Nat} → Vec α n → Vec β n
  | _, nil => nil
  | _, cons a xs => cons (f a) (xs.map f)

/-- A vector of length `n` has a list of length `n`. Version 2: the new name of `toList_length`. -/
theorem length_toList {α : Type} {n : Nat} (xs : Vec α n) : xs.toList.length = n := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp only [toList, List.length_cons, ih]

/-- The list of a mapped vector is the mapped list. Version 2: no longer tagged `@[simp]`. -/
theorem toList_map {α β : Type} (f : α → β) {n : Nat} (xs : Vec α n) :
    (xs.map f).toList = xs.toList.map f := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp only [map, toList, List.map_cons, ih]

end Vec

end VecLib
