-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MapKeepsLength
Warm-up 40-01-ex1. `Vec.map` applies a function to every value of a vector, and its type says the
length does not change. Three facts about it, each a blank proof: `map` and `toList` can be done in
either order, two maps in a row are one map, and mapping the function that changes nothing changes
nothing. Nothing here is about how fast `map` runs.
-/
namespace MapKeepsLength

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- Apply `f` to every value; the result has the same length. -/
def Vec.map {α β : Type} (f : α → β) {n : Nat} : Vec α n → Vec β n
  | nil => nil
  | cons a xs => cons (f a) (xs.map f)

/-- Mapping a vector, then forgetting its length, gives the list you get by forgetting first and
mapping the list. -/
theorem toList_map {α β : Type} {n : Nat} (f : α → β) (xs : Vec α n) :
    (xs.map f).toList = xs.toList.map f := by
  -- >>> GAP g1 (warm-up): map, then forget the length; or forget, then map.
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    show f a :: (xs.map f).toList = f a :: xs.toList.map f
    rw [ih]
  -- <<< GAP g1

/-- Two maps in a row are one map, by the composite function. -/
theorem map_map {α β γ : Type} {n : Nat} (f : α → β) (g : β → γ) (xs : Vec α n) :
    (xs.map f).map g = xs.map (fun a => g (f a)) := by
  -- >>> GAP g2 (warm-up): two maps in a row are one map.
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    show Vec.cons (g (f a)) ((xs.map f).map g) = Vec.cons (g (f a)) (xs.map (fun a => g (f a)))
    rw [ih]
  -- <<< GAP g2

/-- Mapping the function that returns its input gives back the same vector. -/
theorem map_id {α : Type} {n : Nat} (xs : Vec α n) : xs.map (fun a => a) = xs := by
  -- >>> GAP g3 (warm-up): the map that changes nothing.
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    show Vec.cons a (xs.map (fun a => a)) = Vec.cons a xs
    rw [ih]
  -- <<< GAP g3

end MapKeepsLength
