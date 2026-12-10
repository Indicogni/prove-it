-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ReverseByAppend
Lesson 40-05. Another way to reverse a vector: reverse the rest, then append the one-value vector
holding the first value. `append` is the chapter's version, with the length `m + n`. Which length
does the `cons` case build, which length does the type promise, and do the two compute to the same
term?
-/
namespace ReverseByAppend

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The values of `xs`, then the values of `ys`; the length computes along the recursion on `xs`. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- The values in the opposite order, built with `append`. -/
def Vec.reverse {α : Type} {n : Nat} : Vec α n → Vec α n
  | nil => nil
  | cons a xs => xs.reverse.append (cons a nil)

end ReverseByAppend
