-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InductionNeedsVariable
Lesson 40-03. `xs` is a vector of length `n + 1`. Induction on `xs` would need a statement about
vectors of every length, so Lean must replace the length by a variable. Here the length is
`n + 1`, not a variable. What does Lean say, and what could you induct on instead?
-/
namespace InductionNeedsVariable

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Add up the values. -/
def Vec.sum {n : Nat} : Vec Nat n → Nat
  | nil => 0
  | cons a xs => a + xs.sum

theorem sum_ge_zero {n : Nat} (xs : Vec Nat (n + 1)) : 0 ≤ xs.sum := by
  induction xs

end InductionNeedsVariable
