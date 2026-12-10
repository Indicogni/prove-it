-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ArrowIsNotCast
Lesson 40-04. `cast h a` is defined as `h ▸ a`. Here a lemma is stated with `▸`, and the goal is
written with `cast`. Does `rw` with the lemma find the pattern in the goal?
-/
namespace ArrowIsNotCast

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The values of `xs`, then the values of `ys`; the length computes along the recursion. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- The lemma about two variable lengths, stated with `▸`. -/
theorem toList_arrow {α : Type} {p q : Nat} (h : p = q) (xs : Vec α p) :
    (h ▸ xs).toList = xs.toList := by
  cases h
  rfl

/-- The goal is stated with `cast`. -/
example {n : Nat} (xs : Vec Nat n) :
    (cast (congrArg (Vec Nat) (Nat.zero_add n)) (xs.append Vec.nil)).toList = xs.toList := by
  rw [toList_arrow]

end ArrowIsNotCast
