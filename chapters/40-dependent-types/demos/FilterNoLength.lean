-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FilterNoLength
Lesson 40-05. Keep the readings of a batch that pass a test, in the vector design. Every type of
`Vec` needs a length, and this attempt promises the input's length `n`. When the first value fails
the test, which length does the result really have, and which length did the type promise?
-/
namespace FilterNoLength

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The values that pass the test `p`, in order, with the length the type promises. -/
def Vec.filter {α : Type} (p : α → Bool) {n : Nat} : Vec α n → Vec α n
  | nil => nil
  | cons a xs => if p a then cons a (xs.filter p) else xs.filter p

end FilterNoLength
