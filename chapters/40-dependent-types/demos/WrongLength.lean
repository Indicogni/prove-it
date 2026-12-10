-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrongLength
Lesson 40-01. A vector of one number, declared as a vector of two. Does Lean accept the line and
fail later, when the program runs, or does it refuse the line itself? If it refuses, which part
of the line does it point at?
-/
namespace WrongLength

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Two readings from a sensor, or so the type says. -/
def readings : Vec Nat 2 := Vec.cons 1 Vec.nil

end WrongLength
