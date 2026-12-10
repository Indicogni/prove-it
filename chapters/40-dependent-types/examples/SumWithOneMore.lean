-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumWithOneMore
Lesson 40-05. One more reading arrives at the end of a batch: the total grows by that reading. The
same fact in two designs, the vector `Vec` with its length in its type, and a plain `List` with no
length anywhere. Step through both proofs: where do the two contexts differ, and does the
difference change a single tactic?
-/
namespace SumWithOneMore

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Put `b` at the end: one value more. -/
def Vec.snoc {α : Type} {n : Nat} : Vec α n → α → Vec α (n + 1)
  | nil, b => cons b nil
  | cons a xs, b => cons a (xs.snoc b)

/-- The total of a batch of readings. -/
def Vec.sum {n : Nat} : Vec Nat n → Nat
  | nil => 0
  | cons a xs => a + xs.sum

/-- The total of a plain list of readings. -/
def sumL : List Nat → Nat
  | [] => 0
  | a :: as => a + sumL as

/-- In the vector design: a batch of `n` readings with `a` added at the end. -/
theorem sum_snoc {n : Nat} (xs : Vec Nat n) (a : Nat) : (xs.snoc a).sum = xs.sum + a := by
  induction xs -- @at v1
  case nil =>
    show a + 0 = 0 + a -- @at v2
    omega -- @at v3
  case cons b ys ih =>
    show b + (ys.snoc a).sum = b + ys.sum + a -- @at v4
    rw [ih] -- @at v5
    omega -- @at v6

/-- In the plain design: a list of readings with `a` added at the end. -/
theorem sumL_append_one (xs : List Nat) (a : Nat) : sumL (xs ++ [a]) = sumL xs + a := by
  induction xs -- @at l1
  case nil =>
    show a + 0 = 0 + a -- @at l2
    omega -- @at l3
  case cons b ys ih =>
    show b + sumL (ys ++ [a]) = b + sumL ys + a -- @at l4
    rw [ih] -- @at l5
    omega -- @at l6

end SumWithOneMore
