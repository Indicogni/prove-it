-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RwAtKeepsOld
Lesson 40-03 (M29). `rw [h]` on the goal fails, so rewrite the vector instead: `rw [h] at xs`.
Read the context after it: how many vectors are there, which one does the goal talk about, and what
is the other one good for?
-/
namespace RwAtKeepsOld

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

theorem two_values {n : Nat} (xs : Vec Nat n) (h : n = 2) : xs.toList.length = 2 := by
  rw [h] at xs -- @at r1
  sorry

end RwAtKeepsOld
