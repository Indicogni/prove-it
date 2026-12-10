-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MergedBatch
Lesson 40-03. Two batches, of `n` and `m` readings, were merged into one vector `xs`, and together
they hold at least one reading. Is the list of `xs` ever empty? `cases xs` cannot start this proof
(`demos/CasesNeedsVariable.lean`): what has to change first? The file models counts only.
-/
namespace MergedBatch

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- A merged batch with at least one reading lists at least one. Which hypothesis survives
`generalize`, and which case does it rule out? -/
theorem merged_nonempty {n m : Nat} (xs : Vec Nat (n + m)) (h : 0 < n + m) :
    xs.toList ≠ [] := by
  generalize hk : n + m = k at xs -- @at g1
  cases xs with -- @at g2
  | nil => omega -- @at g3
  | cons a ys => simp [Vec.toList] -- @at g4

end MergedBatch
