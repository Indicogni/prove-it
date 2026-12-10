-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CasesNeedsVariable
Lessons 40-02 and 40-03. `cases xs` asks which constructor built `xs`. Here the length of `xs` is
`n + m`, not a variable and not of the form `k + 1`. Lean must decide, for each constructor,
whether its length can equal `n + m`. Read the equation it reports: why can it not solve it?
-/
namespace CasesNeedsVariable

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

theorem nonempty {α : Type} {n m : Nat} (xs : Vec α (n + m)) (h : 0 < n + m) :
    xs.toList ≠ [] := by
  cases xs

end CasesNeedsVariable
