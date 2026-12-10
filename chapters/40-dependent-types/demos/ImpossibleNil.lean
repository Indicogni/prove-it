-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ImpossibleNil
Lesson 40-02's error. A careful programmer adds the `nil` case to `head`, to be safe, with a
placeholder answer. Lean refuses the pattern itself. Read the two types in the message: why can
`nil` never have the type this function expects?
-/
namespace ImpossibleNil

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The first value, with a "safe" default for the empty vector. -/
def Vec.headOr {n : Nat} : Vec Nat (n + 1) → Nat
  | nil => 0
  | cons a _ => a

end ImpossibleNil
