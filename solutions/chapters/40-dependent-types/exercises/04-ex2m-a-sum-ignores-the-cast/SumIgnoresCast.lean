-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumIgnoresCast
Core (math) for lesson 40-04. A vector of `n` natural numbers, read as the coefficients of a
linear form or the terms of a finite sum. Moving it along an equation between lengths, or appending
the empty vector, changes its type and leaves its sum alone. Prove both, and use the first.
-/
namespace SumIgnoresCast

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The values of `xs`, then the values of `ys`; the length computes along the recursion. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- The sum of the entries. -/
def Vec.sum {n : Nat} : Vec Nat n → Nat
  | nil => 0
  | cons a xs => a + xs.sum

/-- The sum of two vectors appended is the sum of the sums. -/
theorem sum_append {n m : Nat} (xs : Vec Nat n) (ys : Vec Nat m) :
    (xs.append ys).sum = xs.sum + ys.sum := by
  induction xs with
  | nil => simp [Vec.append, Vec.sum]
  | cons a xs ih => simp [Vec.append, Vec.sum, ih, Nat.add_assoc]

/-- Moving a vector along any equation between lengths keeps its sum. -/
theorem sum_cast {p q : Nat} (h : p = q) (xs : Vec Nat p) : (cast (congrArg (Vec Nat) h) xs).sum = xs.sum := by
  -- >>> GAP g1 (core): the moved vector has the same sum.
  cases h
  rfl
  -- <<< GAP g1

/-- A divisor of the sum divides the sum of the moved vector. -/
theorem dvd_sum_cast {d p q : Nat} (h : p = q) (xs : Vec Nat p) (hd : d ∣ xs.sum) :
    d ∣ (cast (congrArg (Vec Nat) h) xs).sum := by
  -- >>> GAP g2 (core): d divides the sum of the moved vector.
  rw [sum_cast h]
  exact hd
  -- <<< GAP g2

/-- An earlier attempt at appending, kept for comparison: it adds 1 to every term of the first
vector. -/
def Vec.appendBump {n m : Nat} : Vec Nat n → Vec Nat m → Vec Nat (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons (a + 1) (xs.appendBump ys)

/-- The statement that appending the empty vector with `app` leaves the sum of any vector alone. -/
-- >>> GAP s1 (statement): `app` with the empty vector on the right never changes the sum.
def EmptyKeepsSum (app : {n m : Nat} → Vec Nat n → Vec Nat m → Vec Nat (m + n)) : Prop :=
  ∀ {n : Nat} (xs : Vec Nat n), (app xs Vec.nil).sum = xs.sum
-- <<< GAP s1

/-- Appending the empty vector keeps the sum: an equation between two numbers. -/
theorem sum_append_nil : EmptyKeepsSum Vec.append := by
  -- >>> GAP g3 (core): your statement, for `append`.
  intro n xs
  simp [sum_append, Vec.sum]
  -- <<< GAP g3

/-- Kill: the append that adds 1 to every term changes the sum. -/
theorem kills_appendBump : ¬ EmptyKeepsSum Vec.appendBump := by
  -- >>> GAP g4 (core): one short vector is enough.
  intro h
  exact absurd (h (Vec.cons 0 Vec.nil)) (by decide)
  -- <<< GAP g4

/-- Witness: `sum_cast` on the vector (5, 7), moved along `0 + 2 = 2`. -/
theorem sum_cast_witness :
    (cast (congrArg (Vec Nat) (Nat.zero_add 2)) (Vec.cons 5 (Vec.cons 7 Vec.nil) : Vec Nat (0 + 2))).sum
      = (Vec.cons 5 (Vec.cons 7 Vec.nil) : Vec Nat (0 + 2)).sum :=
  sum_cast (Nat.zero_add 2) _

/-- Witness: `dvd_sum_cast` with 3, which divides 5 + 7. -/
theorem dvd_sum_cast_witness :
    3 ∣ (cast (congrArg (Vec Nat) (Nat.zero_add 2)) (Vec.cons 5 (Vec.cons 7 Vec.nil) : Vec Nat (0 + 2))).sum :=
  dvd_sum_cast (Nat.zero_add 2) _ ⟨4, rfl⟩

end SumIgnoresCast
