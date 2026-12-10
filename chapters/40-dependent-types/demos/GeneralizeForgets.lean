-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GeneralizeForgets
Lesson 40-03. The merged batch once more: `xs` has length `n + m`, and `h` says that is above 0.
This time `generalize` is written without a name for the equation. The `cases` step goes through.
Which case can no longer be closed, and what fact is missing from it?
-/
namespace GeneralizeForgets

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

theorem merged_nonempty {n m : Nat} (xs : Vec Nat (n + m)) (h : 0 < n + m) :
    xs.toList ≠ [] := by
  generalize n + m = k at xs
  cases xs with
  | nil => omega
  | cons a ys => simp [Vec.toList]

end GeneralizeForgets
