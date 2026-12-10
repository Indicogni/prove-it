-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GeneralizeOnePlace
Lesson 40-03. A batch `xs` of `n + m` readings, and a proof `h` that `n + m` is above 0. The goal
uses both: `xs.first h` needs the proof to know the batch is not empty. `generalize` is told to
replace `n + m` in `xs` only. Why does Lean refuse, when the same line worked for `merged_nonempty`?
-/
namespace GeneralizeOnePlace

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
  generalize hk : n + m = k at xs
  cases xs with
  | nil => omega
  | cons a ys => simp [Vec.first, Vec.toList]

end GeneralizeOnePlace
