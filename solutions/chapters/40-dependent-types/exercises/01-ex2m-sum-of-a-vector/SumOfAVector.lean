-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumOfAVector
Core 40-01-ex2m (math lens). A vector of `n` natural numbers is a point with `n` coordinates, or the
coefficients of a polynomial of degree below `n`. You write `Vec.sum`, the sum of its entries, and
prove what it does: on one vector, on a joined vector, and on a vector whose entries are all equal.
Nothing here is about integers, reals or overflow.
-/
namespace SumOfAVector

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The entries of `xs`, then the entries of `ys`; the length computes along the recursion. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- The vector of length `n` whose entries are all `a`. -/
def Vec.replicate {α : Type} (n : Nat) (a : α) : Vec α n :=
  match n with
  | 0 => nil
  | k + 1 => cons a (Vec.replicate k a)

/-- An earlier attempt, kept for comparison: it returns the largest entry, not the sum. -/
def Vec.largest {n : Nat} : Vec Nat n → Nat
  | nil => 0
  | cons a xs => max a xs.largest

/-- The sum of the entries of `xs`; the empty vector sums to 0. -/
-- >>> GAP s1 (core): the sum of the entries of a vector of natural numbers.
def Vec.sum {n : Nat} : Vec Nat n → Nat
  | nil => 0
  | cons a xs => a + xs.sum
-- <<< GAP s1

/-- The entries 3, 1 and 4 sum to 8. -/
theorem kills_three : (Vec.cons 3 (Vec.cons 1 (Vec.cons 4 Vec.nil))).sum = 8 := by
  -- >>> GAP g1 (core): both sides compute to the same number.
  rfl
  -- <<< GAP g1

/-- The empty vector sums to 0. -/
theorem kills_empty : (Vec.nil : Vec Nat 0).sum = 0 := by
  -- >>> GAP g2 (core): both sides compute to the same number.
  rfl
  -- <<< GAP g2

/-- The statement that a function `s` from vectors to numbers adds up over a join. -/
-- >>> GAP s2 (statement): `s` of a joined vector is `s` of the first plus `s` of the second.
def AddsOverJoins (s : {n : Nat} → Vec Nat n → Nat) : Prop :=
  ∀ {n m : Nat} (xs : Vec Nat n) (ys : Vec Nat m), s (xs.append ys) = s xs + s ys
-- <<< GAP s2

/-- The sum of a joined vector is the sum of the sums. -/
theorem sum_append : AddsOverJoins Vec.sum := by
  -- >>> GAP g3 (core): your statement, for your `sum`.
  intro n m xs ys
  induction xs with
  | nil => simp [Vec.append, Vec.sum]
  | cons a xs ih => simp only [Vec.append, Vec.sum, ih, Nat.add_assoc]
  -- <<< GAP g3

/-- Kill: the largest entry does not add up over a join. -/
theorem kills_largest : ¬ AddsOverJoins Vec.largest := by
  -- >>> GAP g5 (core): two short vectors are enough.
  intro h
  exact absurd (h (Vec.cons 1 Vec.nil) (Vec.cons 1 Vec.nil)) (by decide)
  -- <<< GAP g5

/-- `n` entries, each equal to `a`, sum to `n * a`. -/
theorem sum_replicate (n a : Nat) : (Vec.replicate n a).sum = n * a := by
  -- >>> GAP g4 (core): a vector whose entries are all equal.
  induction n with
  | zero => simp [Vec.replicate, Vec.sum]
  | succ k ih =>
    show a + (Vec.replicate k a).sum = (k + 1) * a
    rw [ih, Nat.add_mul]
    omega
  -- <<< GAP g4

end SumOfAVector
