-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RewriteBeforeShow
Lesson 40-01. The proof of `toList_append` from `examples/AppendLengths.lean`, with the `show` line
of the `cons` case left out. The induction hypothesis `ih` is about `(xs.append ys).toList`. Does
`rw [ih]` find that term in the goal as Lean prints it?
-/
namespace RewriteBeforeShow

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- The values of `xs`, then the values of `ys`. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- The lesson's theorem, without the `show` line. -/
theorem toList_append {α : Type} {n m : Nat} (xs : Vec α n) (ys : Vec α m) :
    (xs.append ys).toList = xs.toList ++ ys.toList := by
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    rw [ih]

end RewriteBeforeShow
