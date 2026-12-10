-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ReverseTwice
Stretch 40-05-ex3. A batch of sensor readings is reversed for a display that shows the newest
first, and reversed again for storage. In the vector design, `reverse` is built from `snoc`, whose
length `n + 1` computes along its recursion, so "reversing twice gives back the batch" is a
statement with no cast. You prove it. The file says nothing about the cost of `snoc`.
-/
namespace ReverseTwice

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Put `b` at the end: one value more. -/
def Vec.snoc {α : Type} {n : Nat} : Vec α n → α → Vec α (n + 1)
  | nil, b => cons b nil
  | cons a xs, b => cons a (xs.snoc b)

/-- The values in the opposite order: reverse the rest, then put the first value at the end. -/
def Vec.reverse {α : Type} {n : Nat} : Vec α n → Vec α n
  | nil => nil
  | cons a xs => xs.reverse.snoc a

-- >>> GAP helpers (stretch): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- Reversing a batch with `a` at the end puts `a` at the front. Both sides have the type
`Vec α (n + 1)`: why? -/
theorem reverse_snoc {α : Type} {n : Nat} (xs : Vec α n) (a : α) :
    (xs.snoc a).reverse = Vec.cons a xs.reverse := by
  -- >>> GAP g1 (stretch): reversing a batch with `a` at the end.
  induction xs with
  | nil => rfl
  | cons b ys ih => simp only [Vec.snoc, Vec.reverse, ih]
  -- <<< GAP g1

/-- Reversing twice gives back the batch. Which earlier theorem does the step need? -/
theorem reverse_reverse {α : Type} {n : Nat} (xs : Vec α n) : xs.reverse.reverse = xs := by
  -- >>> GAP g2 (stretch): reversing twice.
  induction xs with
  | nil => rfl
  | cons a ys ih => simp only [Vec.reverse, reverse_snoc, ih]
  -- <<< GAP g2

end ReverseTwice
