-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EmptyOnTheRight
Warm-up 40-05-ex1. One fact, "appending the empty batch on the right changes nothing", in three
designs for a batch of exactly `n` values: a vector `Vec` whose length is an index, a list stored
with a proof of its length (`VecS`), and a plain `List`. The file says nothing about speed or
memory.
-/
namespace EmptyOnTheRight

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- The values of `xs`, then the values of `ys`; the length computes along the recursion on `xs`. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- A batch of exactly `n` values: a list, and a proof that its length is `n`. -/
abbrev VecS (α : Type) (n : Nat) : Type := {xs : List α // xs.length = n}

/-- The empty batch. -/
def VecS.nil {α : Type} : VecS α 0 := ⟨[], rfl⟩

/-- The values of `xs`, then the values of `ys`; the new length proof is built from the old two. -/
def VecS.append {α : Type} {n m : Nat} (xs : VecS α n) (ys : VecS α m) : VecS α (n + m) :=
  ⟨xs.val ++ ys.val, by simp [xs.property, ys.property]⟩

/-- With the proof beside the list: the two sides have the type `VecS α (n + 0)` and `VecS α n`,
and `n + 0` computes to `n`, so this is a statement. Which part of `xs` does the proof have to
look at? -/
theorem VecS.append_nil {α : Type} {n : Nat} (xs : VecS α n) : xs.append VecS.nil = xs := by
  -- >>> GAP g1 (warm-up): the empty batch on the right, with the proof beside the list.
  obtain ⟨l, h⟩ := xs
  simp [VecS.append, VecS.nil]
  -- <<< GAP g1

/-- With the length as an index: `xs.append Vec.nil = xs` would compare `Vec α (0 + n)` with
`Vec α n` (lesson 40-04), so the statement compares the lists underneath instead. -/
theorem Vec.toList_append_nil {α : Type} {n : Nat} (xs : Vec α n) :
    (xs.append Vec.nil).toList = xs.toList := by
  -- >>> GAP g2 (warm-up): the empty batch on the right, through the lists.
  induction xs with
  | nil => rfl
  | cons a ys ih => simp [Vec.append, Vec.toList, ih]
  -- <<< GAP g2

/-- With no length in the type at all: a plain list. -/
theorem list_append_nil {α : Type} (xs : List α) : xs ++ [] = xs := by
  -- >>> GAP g3 (warm-up): the empty list on the right.
  induction xs with
  | nil => rfl
  | cons a ys ih => simp
  -- <<< GAP g3

end EmptyOnTheRight
