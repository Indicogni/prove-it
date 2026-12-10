-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AppendNilThreeWays
Lesson 40-04. Appending the empty vector on the right should give back the same values. The file
says so three ways: with `cast`, with `HEq`, and with statements about the lists and the sums. As
you step through, ask of each way what a later proof must do to use it.
-/
namespace AppendNilThreeWays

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

/-- The sum of the entries of a vector of natural numbers. -/
def Vec.sum {n : Nat} : Vec Nat n → Nat
  | nil => 0
  | cons a xs => a + xs.sum

/-- The list of an append is the two lists, one after the other. -/
theorem toList_append {α : Type} {n m : Nat} (xs : Vec α n) (ys : Vec α m) :
    (xs.append ys).toList = xs.toList ++ ys.toList := by
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    show a :: (xs.append ys).toList = a :: (xs.toList ++ ys.toList)
    rw [ih]

/-- Way one, the helper: a cast of `cons a xs` along `p + 1 = q + 1` is `cons a` of a cast of
`xs` along `p = q`. Both lengths are variables here. -/
theorem cast_cons {α : Type} {p q : Nat} (h : p = q) (a : α) (xs : Vec α p) :
    cast (congrArg (fun k => Vec α (k + 1)) h) (Vec.cons a xs)
      = Vec.cons a (cast (congrArg (Vec α) h) xs) := by
  cases h -- @at c1
  rfl -- @at c2

/-- Way one: move `xs.append Vec.nil` along `0 + n = n`, then compare with `=`. -/
theorem append_nil_cast {α : Type} {n : Nat} (xs : Vec α n) :
    cast (congrArg (Vec α) (Nat.zero_add n)) (xs.append Vec.nil) = xs := by
  induction xs with
  | nil => rfl -- @at a1
  | cons a xs ih =>
    refine (cast_cons (Nat.zero_add _) a _).trans ?_ -- @at a2
    rw [ih] -- @at a3

/-- Way two, the helper: `cons a` keeps heterogeneous equality, when the two lengths are equal. -/
theorem cons_heq {α : Type} {p q : Nat} (h : p = q) (a : α) (xs : Vec α p) (ys : Vec α q)
    (hxy : HEq xs ys) : HEq (Vec.cons a xs) (Vec.cons a ys) := by
  cases h -- @at h1
  cases hxy -- @at h2
  rfl -- @at h3

/-- Way two: compare `xs.append Vec.nil` and `xs` across their two types. -/
theorem append_nil_heq {α : Type} {n : Nat} (xs : Vec α n) : HEq (xs.append Vec.nil) xs := by
  induction xs with
  | nil => rfl -- @at e1
  | cons a xs ih => exact cons_heq (Nat.zero_add _) a _ _ ih -- @at e2

/-- Way three, for programs: the two vectors hold the same values, as lists, which have one type. -/
theorem append_nil_toList {α : Type} {n : Nat} (xs : Vec α n) :
    (xs.append Vec.nil).toList = xs.toList := by
  rw [toList_append] -- @at t1
  exact List.append_nil _ -- @at t2

/-- Way three, for numbers: two vectors that agree across their types have equal sums. -/
theorem sum_heq {p q : Nat} (h : p = q) (xs : Vec Nat p) (ys : Vec Nat q) (hxy : HEq xs ys) :
    xs.sum = ys.sum := by
  cases h -- @at s1
  cases hxy -- @at s2
  rfl -- @at s3

/-- Way three, for numbers: appending the empty vector keeps the sum, an equation between two
numbers. -/
theorem sum_append_nil {n : Nat} (xs : Vec Nat n) : (xs.append Vec.nil).sum = xs.sum :=
  sum_heq (Nat.zero_add n) _ _ (append_nil_heq xs)

end AppendNilThreeWays
