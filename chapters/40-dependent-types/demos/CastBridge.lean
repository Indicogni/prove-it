-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CastBridge
Lesson 40-04. `append_nil` stated with a cast, and a later goal about the list of the cast vector.
`rw`, `simp` and `rfl` cannot remove the cast (`CastWontLeave.lean`), and `cases` cannot take
`0 + n = n` apart. Here a lemma about two variable lengths is proved first and used on that goal.
After `rw [toList_cast, toList_append]`, how many goals are left, and where does the second come
from?
-/
namespace CastBridge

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

/-- The list of an append is the two lists, one after the other. -/
theorem toList_append {α : Type} {n m : Nat} (xs : Vec α n) (ys : Vec α m) :
    (xs.append ys).toList = xs.toList ++ ys.toList := by
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    show a :: (xs.append ys).toList = a :: (xs.toList ++ ys.toList)
    rw [ih]

/-- Moving a vector along an equation between two variable lengths keeps its list. -/
theorem toList_cast {α : Type} {p q : Nat} (h : p = q) (xs : Vec α p) :
    (cast (congrArg (Vec α) h) xs).toList = xs.toList := by
  cases h -- @at c1
  rfl -- @at c2

/-- The goal of commit b, closed with the lemma about two variable lengths. -/
theorem toList_append_nil_cast {n : Nat} (xs : Vec Nat n) :
    (cast (congrArg (Vec Nat) (Nat.zero_add n)) (xs.append Vec.nil)).toList = xs.toList := by
  rw [toList_cast, toList_append] -- @at b1
  · exact List.append_nil _ -- @at b2
  · exact Nat.zero_add n -- @at b3

/-- The same move without a separate lemma: make `0 + n` a variable first, as in lesson 40-03. -/
theorem toList_cast_zero_add {n : Nat} (h : 0 + n = n) (xs : Vec Nat (0 + n)) :
    (cast (congrArg (Vec Nat) h) xs).toList = xs.toList := by
  generalize 0 + n = k at h xs -- @at g1
  cases h -- @at g2
  rfl -- @at g3

end CastBridge
