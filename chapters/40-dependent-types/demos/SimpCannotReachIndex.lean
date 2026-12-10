-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpCannotReachIndex
Lesson 40-03. Lean's explanation after a failed rewrite suggests `simp` for "certain kinds of
dependencies". Here is the chapter's first goal again: `n` hides in the type of `xs`. Does
`simp only [h]` succeed where `rw [h]` failed?
-/
namespace SimpCannotReachIndex

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

theorem two_values {n : Nat} (xs : Vec Nat n) (h : n = 2) : xs.toList.length = 2 := by
  simp only [h]

end SimpCannotReachIndex
