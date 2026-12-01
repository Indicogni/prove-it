-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PeanoArith
Peano's natural numbers as an inductive type, as in lesson 02-00, with addition supplied as the
lesson wrote it. You write two functions: the predecessor, which has no answer at zero and so
returns an `Option`, and multiplication, by recursion on its second argument. You write function
bodies, not proofs.
-/
namespace PeanoArith

/-- Peano's natural numbers: `zero`, or the successor `succ n` of a natural number `n`. -/
inductive MyNat where
  | zero
  | succ (n : MyNat)

/-- The same number as a `Nat`, to read an answer at a glance. -/
def MyNat.toNat (n : MyNat) : Nat :=
  match n with
  | MyNat.zero => 0
  | MyNat.succ k => MyNat.toNat k + 1

/-- The number two. -/
def two : MyNat := MyNat.succ (MyNat.succ MyNat.zero)

/-- The number three. -/
def three : MyNat := MyNat.succ two

/-- The number four. -/
def four : MyNat := MyNat.succ three

/-- Addition, by recursion on `n`, as in lesson 02-00: m + 0 = m, and m + succ k = succ (m + k). -/
def MyNat.add (m n : MyNat) : MyNat :=
  match n with
  | MyNat.zero => m
  | MyNat.succ k => MyNat.succ (MyNat.add m k)

/-- The number before `n`: `none` for zero, which has no predecessor, and `some k` for `succ k`. -/
def MyNat.pred (n : MyNat) : Option MyNat :=
  -- >>> GAP g1 (core): match on n; zero has no predecessor; the predecessor of succ k is k
  match n with
  | MyNat.zero => none
  | MyNat.succ k => some k
  -- <<< GAP g1

/-- Multiplication, by recursion on `n`: m ⋅ 0 = 0, and m ⋅ succ k = m ⋅ k + m. -/
def MyNat.mul (m n : MyNat) : MyNat :=
  -- >>> GAP g2 (core): match on n, one row per constructor; use MyNat.add in the succ row
  match n with
  | MyNat.zero => MyNat.zero
  | MyNat.succ k => MyNat.add (MyNat.mul m k) m
  -- <<< GAP g2

end PeanoArith
