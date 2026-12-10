-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OneMoreReading
Core 40-01-ex2 (code lens). A batch of sensor readings is a vector, its length in its type. A new
reading arrives and goes at the end of the batch. You write `Vec.snoc`, whose type is fixed: one
reading more than before. Then you prove what it does, on two real batches and for every batch.
Nothing here models time stamps or a buffer that drops old readings.
-/
namespace OneMoreReading

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- The batch `xs` with the reading `a` added at the end, after every reading already there. -/
-- >>> GAP s1 (core): the batch with the new reading after every reading already there.
def Vec.snoc {α : Type} {n : Nat} : Vec α n → α → Vec α (n + 1)
  | nil, a => cons a nil
  | cons b xs, a => cons b (xs.snoc a)
-- <<< GAP s1

/-- A reading added to the empty batch is the whole batch. -/
theorem kills_empty : (Vec.nil : Vec Nat 0).snoc 4 = Vec.cons 4 Vec.nil := by
  -- >>> GAP g1 (core): both sides compute to the same vector.
  rfl
  -- <<< GAP g1

/-- The reading 11 goes after 12 and 15, not before them. -/
theorem kills_three :
    (Vec.cons 12 (Vec.cons 15 Vec.nil)).snoc 11 = Vec.cons 12 (Vec.cons 15 (Vec.cons 11 Vec.nil)) := by
  -- >>> GAP g2 (core): both sides compute to the same vector.
  rfl
  -- <<< GAP g2

/-- An earlier attempt, kept for comparison: it puts the new reading in front of the batch. -/
def Vec.pushFront {n : Nat} (xs : Vec Nat n) (a : Nat) : Vec Nat (n + 1) :=
  Vec.cons a xs

/-- The statement that `s` adds a reading at the end of every batch. -/
-- >>> GAP s2 (statement): `s` adds the reading at the end of every batch.
def AppendsAtEnd (s : {n : Nat} → Vec Nat n → Nat → Vec Nat (n + 1)) : Prop :=
  ∀ {n : Nat} (xs : Vec Nat n) (a : Nat), (s xs a).toList = xs.toList ++ [a]
-- <<< GAP s2

/-- Your `snoc` meets your statement, for every batch. -/
theorem toList_snoc : AppendsAtEnd Vec.snoc := by
  -- >>> GAP g3 (core): for every batch.
  intro n xs a
  induction xs with
  | nil => rfl
  | cons b xs ih =>
    show b :: (xs.snoc a).toList = b :: (xs.toList ++ [a])
    rw [ih]
  -- <<< GAP g3

/-- Kill: the earlier attempt does not meet your statement. -/
theorem kills_pushFront : ¬ AppendsAtEnd Vec.pushFront := by
  -- >>> GAP g4 (core): one batch is enough.
  intro h
  exact absurd (h (Vec.cons 1 Vec.nil) 2) (by decide)
  -- <<< GAP g4

end OneMoreReading
