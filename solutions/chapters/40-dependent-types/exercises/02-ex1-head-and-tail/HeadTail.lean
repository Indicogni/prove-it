-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HeadTail
Warm-up for lesson 40-02. `head` and `tail` take a vector whose length has the form `n + 1`, so
neither has a case for the empty vector. Prove two facts about them. The file models a batch of
values only, not where the values come from.
-/
namespace HeadTail

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Apply `f` to every value; the length does not change. -/
def Vec.map {α β : Type} {n : Nat} (f : α → β) : Vec α n → Vec β n
  | nil => nil
  | cons a xs => cons (f a) (xs.map f)

/-- The first value of a vector that has at least one. -/
def Vec.head {α : Type} {n : Nat} : Vec α (n + 1) → α
  | cons a _ => a

/-- Everything after the first value. -/
def Vec.tail {α : Type} {n : Nat} : Vec α (n + 1) → Vec α n
  | cons _ xs => xs

/-- Convert every value, then take the first; or take the first, then convert it. Same value. -/
theorem head_map {α β : Type} {n : Nat} (f : α → β) (xs : Vec α (n + 1)) :
    (xs.map f).head = f xs.head := by
  -- >>> GAP g1 (warm-up): map, then take the first; or take the first, then map.
  cases xs with
  | cons a ys => rfl
  -- <<< GAP g1

/-- Put the first value back in front of the rest, and you have the vector you started with. -/
theorem cons_head_tail {α : Type} {n : Nat} (xs : Vec α (n + 1)) :
    Vec.cons xs.head xs.tail = xs := by
  -- >>> GAP g2 (warm-up): the head back in front of the tail.
  cases xs with
  | cons a ys => rfl
  -- <<< GAP g2

/-- Two ways to read an empty batch agree at every slot, because there is no slot. -/
theorem empty_reads_agree {α : Type} (g h : Fin 0 → α) : ∀ i : Fin 0, g i = h i := by
  -- >>> GAP g3 (warm-up): a statement about every value of a type with no values.
  nofun
  -- <<< GAP g3

end HeadTail
