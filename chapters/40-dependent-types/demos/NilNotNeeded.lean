-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NilNotNeeded
Lesson 40-02. The tactic `cases` on a vector of length `n + 1`, with an alternative for each
constructor, to be safe. What does Lean say about the `nil` alternative?
-/
namespace NilNotNeeded

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The first value of a vector that has at least one. -/
def Vec.head {α : Type} {n : Nat} : Vec α (n + 1) → α
  | cons a _ => a

/-- Everything after the first value. -/
def Vec.tail {α : Type} {n : Nat} : Vec α (n + 1) → Vec α n
  | cons _ xs => xs

theorem cons_head_tail {α : Type} {n : Nat} (xs : Vec α (n + 1)) :
    Vec.cons xs.head xs.tail = xs := by
  cases xs with
  | nil => rfl
  | cons a ys => rfl

end NilNotNeeded
