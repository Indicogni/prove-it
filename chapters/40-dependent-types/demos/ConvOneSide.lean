-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ConvOneSide
Lesson 40-03. A teammate counted the readings (`hlen`), the configuration says `n` is 2 (`h`), and
the goal asks for the count to match `n`. `n` appears twice in this goal: once in sight, at the
end, and once hidden in the type of `xs`. `conv` lets you point at one place and rewrite only
there. Which `n` is safe to rewrite, and what is left after it?
-/
namespace ConvOneSide

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

theorem length_matches {n : Nat} (xs : Vec Nat n) (h : n = 2) (hlen : xs.toList.length = 2) :
    xs.toList.length = n := by
  conv => rhs; rw [h] -- @at c1
  exact hlen -- @at c2

end ConvOneSide
