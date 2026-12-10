-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WhereTheCostLands
Lesson 40-05. Two designs for a batch of readings: the vector `Vec α n`, whose type carries the
length, and a plain `List α`, with no length anywhere. Each design pays somewhere. Step through
the proofs: which facts does each design have to prove, and which does it get from a type?
-/
namespace WhereTheCostLands

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Put `b` at the end: one value more. -/
def Vec.snoc {α : Type} {n : Nat} : Vec α n → α → Vec α (n + 1)
  | nil, b => cons b nil
  | cons a xs, b => cons a (xs.snoc b)

/-- The values in the opposite order. The type says the length is kept. -/
def Vec.reverse {α : Type} {n : Nat} : Vec α n → Vec α n
  | nil => nil
  | cons a xs => xs.reverse.snoc a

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

/-- Vector design: the empty batch on the right. Why does the statement compare lists? -/
theorem append_nil_toList {α : Type} {n : Nat} (xs : Vec α n) :
    (xs.append Vec.nil).toList = xs.toList := by
  rw [toList_append] -- @at v1
  exact List.append_nil _ -- @at v2

/-- The values of a plain list in the opposite order. Nothing in the type says the length. -/
def reverseL {α : Type} : List α → List α
  | [] => []
  | a :: as => reverseL as ++ [a]

/-- List design: the empty batch on the right, a statement between two lists of one type. -/
theorem appendL_nil {α : Type} (xs : List α) : xs ++ [] = xs := by
  exact List.append_nil xs -- @at l1

/-- List design: one more value at the end is one more in the length. -/
theorem length_append_one {α : Type} (xs : List α) (b : α) : (xs ++ [b]).length = xs.length + 1 := by
  induction xs with
  | nil => rfl -- @at a1
  | cons a as ih =>
    show (as ++ [b]).length + 1 = as.length + 1 + 1 -- @at a2
    rw [ih] -- @at a3

/-- List design: reversing keeps the length. The vector design never states this. Why not? -/
theorem length_reverseL {α : Type} (xs : List α) : (reverseL xs).length = xs.length := by
  induction xs with
  | nil => rfl -- @at r1
  | cons a as ih =>
    show (reverseL as ++ [a]).length = as.length + 1 -- @at r2
    rw [length_append_one, ih] -- @at r3

end WhereTheCostLands
