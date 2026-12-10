-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CastWontLeave
Lesson 40-04. Suppose `append_nil` was stated with a cast. A later proof needs the list of the cast
vector and tries three first moves to get rid of the cast: rewrite `0 + n` to `n`, call `simp`, and
ask for `rfl`. Which of them makes progress, and what does each message say is in the way?
-/
namespace CastWontLeave

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The values of `xs`, then the values of `ys`; the length computes along the recursion. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- First try: rewrite `0 + n` to `n`. -/
example {n : Nat} (xs : Vec Nat n) :
    (cast (congrArg (Vec Nat) (Nat.zero_add n)) (xs.append Vec.nil)).toList = xs.toList := by
  rw [Nat.zero_add]

/-- Second try: `simp`. -/
example {n : Nat} (xs : Vec Nat n) :
    (cast (congrArg (Vec Nat) (Nat.zero_add n)) (xs.append Vec.nil)).toList = xs.toList := by
  simp

/-- Third try: compute both sides. -/
example {n : Nat} (xs : Vec Nat n) :
    (cast (congrArg (Vec Nat) (Nat.zero_add n)) (xs.append Vec.nil)).toList = xs.toList := by
  rfl

end CastWontLeave
