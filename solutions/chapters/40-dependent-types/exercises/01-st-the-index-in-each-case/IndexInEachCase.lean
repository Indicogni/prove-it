-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IndexInEachCase
Read-the-state item 40-01-st. Mapping a joined vector is joining the mapped vectors. A teammate
started the proof with `induction xs` (anchor `i1`), with no names for the cases, and stopped. Read
the state after that line, answer the questions in `ANSWERS.toml`, then finish the proof. Nothing
here is about how fast either side runs.
-/
namespace IndexInEachCase

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Apply `f` to every value; the result has the same length. -/
def Vec.map {α β : Type} (f : α → β) {n : Nat} : Vec α n → Vec β n
  | nil => nil
  | cons a xs => cons (f a) (xs.map f)

/-- The values of `xs`, then the values of `ys`; the length computes along the recursion. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- Mapping a joined vector gives the same vector as joining the mapped parts. After `induction xs`,
how many goals are there, and what length does the tail have in the `cons` case? -/
theorem map_append {α β : Type} {n m : Nat} (f : α → β) (xs : Vec α n) (ys : Vec α m) :
    (xs.append ys).map f = (xs.map f).append (ys.map f) := by
  induction xs -- @at i1
  case nil => rfl
  -- >>> GAP g1 (read-state): name the hypotheses of the cons case, then close it.
  case cons a xs ih =>
    show Vec.cons (f a) ((xs.append ys).map f) = Vec.cons (f a) ((xs.map f).append (ys.map f))
    rw [ih]
  -- <<< GAP g1

end IndexInEachCase
