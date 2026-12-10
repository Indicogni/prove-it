-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GeneralizeEveryPlace
Lesson 40-03. The batch of `GeneralizeOnePlace` once more: `xs` has `n + m` readings, `h` says
`n + m` is above 0, and the goal uses both. This time `generalize` is told every place where
`n + m` occurs, `at xs h`, so `xs`, `h` and the goal all speak of the new variable `k` together.
-/
namespace GeneralizeEveryPlace

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- The first reading of a batch that `h` says is not empty. No case for `nil`: it would need
`0 < 0`, which no proof has. -/
def Vec.first {n : Nat} (xs : Vec Nat n) (h : 0 < n) : Nat :=
  match xs, h with
  | cons a _, _ => a

theorem first_mem {n m : Nat} (xs : Vec Nat (n + m)) (h : 0 < n + m) :
    xs.first h ∈ xs.toList := by
  generalize hk : n + m = k at xs h
  cases xs with
  | nil => omega
  | cons a ys => simp [Vec.first, Vec.toList]

end GeneralizeEveryPlace
