-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindSeesThroughCast
Lesson 40-04, for a path that took lesson 10-03. `rw`, `simp` and `rfl` leave a cast where it is
(`CastWontLeave.lean`). `grind` works differently: it collects equal terms into classes, and it may put a value
and the same value moved along a type equation in one class. Which of these goals does it close,
and which lemmas does it need to be told about?
-/
namespace GrindSeesThroughCast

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

/-- Moving a vector along an equation between two variable lengths keeps its list: `grind`, with
no lemma given. -/
theorem toList_cast {α : Type} {p q : Nat} (h : p = q) (xs : Vec α p) :
    (cast (congrArg (Vec α) h) xs).toList = xs.toList := by
  grind

/-- The goal of commit b: `grind`, told how `toList` and `append` compute. -/
theorem toList_append_nil_cast_grind {n : Nat} (xs : Vec Nat n) :
    (cast (congrArg (Vec Nat) (Nat.zero_add n)) (xs.append Vec.nil)).toList = xs.toList := by
  grind [toList_append, Vec.toList]

end GrindSeesThroughCast
