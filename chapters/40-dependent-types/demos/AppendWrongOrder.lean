-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AppendWrongOrder
Lesson 40-01's error. Appending a vector of length `n` to one of length `m` gives `n + m` values,
and the type says so. The recursion takes the first vector apart, as `List.append` does. Lean
refuses both lines of the definition. Read the two types each message compares: what would Lean
have to compute to see that they are the same?
-/
namespace AppendWrongOrder

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The values of `xs`, then the values of `ys`. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (n + m)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

end AppendWrongOrder
