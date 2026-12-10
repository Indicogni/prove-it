-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CoefficientAt
Core 40-03-ex2m (math). A vector `c` of length `n` holds the coefficients of a polynomial,
`c₀ + c₁ x + … + c₍ₙ₋₁₎ xⁿ⁻¹`. You write `Vec.coeff c i hi`, the coefficient at position `i`,
which needs a proof `hi` that `i` is below `n`. Then you prove what it does, and two facts in which
a proof or a length depends on the term you would like to rewrite. The file treats coefficients as
natural numbers and says nothing about evaluating the polynomial.
-/
namespace CoefficientAt

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Add up the coefficients: the value of the polynomial at `x = 1`. -/
def Vec.sum {n : Nat} : Vec Nat n → Nat
  | nil => 0
  | cons a xs => a + xs.sum

/-- An earlier attempt, kept for comparison: it returns the constant term at every position. -/
def Vec.constTerm : {n : Nat} → Vec Nat n → (i : Nat) → i < n → Nat
  | _, Vec.nil, _, _ => 0
  | _, Vec.cons a _, _, _ => a

/-- The coefficient at position `i` (position 0 holds the constant term), for a position below the
length, as the proof `hi` says. Keep this header as it is. -/
-- >>> GAP s1 (core): the coefficient at position `i`, counting from 0.
def Vec.coeff {n : Nat} (c : Vec Nat n) (i : Nat) (hi : i < n) : Nat :=
  match c, i, hi with
  | Vec.cons a _, 0, _ => a
  | Vec.cons _ rest, i + 1, h => rest.coeff i (by omega)
-- <<< GAP s1

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- The polynomial `3 + 5x + 7x²`: its coefficient at position 1 is 5. -/
theorem coeff_example :
    (Vec.cons 3 (Vec.cons 5 (Vec.cons 7 Vec.nil))).coeff 1 (by decide) = 5 := by
  -- >>> GAP g1 (core): both sides compute to the same number.
  rfl
  -- <<< GAP g1

/-- Position 0 holds the first value. -/
theorem coeff_zero {n : Nat} (a : Nat) (c : Vec Nat n) (h : 0 < n + 1) :
    (Vec.cons a c).coeff 0 h = a := by
  -- >>> GAP g2 (core): both sides compute to the same number.
  rfl
  -- <<< GAP g2

/-- The statement that a coefficient reader `co` sees every coefficient move one position up when a
new constant term is put in front. -/
-- >>> GAP s2 (statement): a new constant term in front moves every coefficient one position up.
def ShiftsUp (co : {n : Nat} → Vec Nat n → (i : Nat) → i < n → Nat) : Prop :=
  ∀ {n : Nat} (a : Nat) (c : Vec Nat n) (i : Nat) (h : i + 1 < n + 1) (hi : i < n),
    co (Vec.cons a c) (i + 1) h = co c i hi
-- <<< GAP s2

/-- Position `i + 1` of `a` in front of `c` is position `i` of `c`. -/
theorem coeff_succ : ShiftsUp Vec.coeff := by
  -- >>> GAP g3 (core): your statement, for your `coeff`.
  intro n a c i h hi
  rfl
  -- <<< GAP g3

/-- Kill: the constant term does not move up. -/
theorem kills_constTerm : ¬ ShiftsUp Vec.constTerm := by
  -- >>> GAP g7 (core): one polynomial and one position are enough.
  intro h
  exact absurd (h 1 (Vec.cons 2 Vec.nil) 0 (by decide) (by decide)) (by decide)
  -- <<< GAP g7

/-- Equal positions give equal coefficients. Which hypothesis mentions `i`, besides the position? -/
theorem coeff_congr {n : Nat} (c : Vec Nat n) (i j : Nat) (hi : i < n) (hj : j < n) (h : i = j) :
    c.coeff i hi = c.coeff j hj := by
  -- >>> GAP g4 (core): a proof mentions `i`; use a tool that can handle it.
  simp only [h]
  -- <<< GAP g4

/-- If `d` divides the coefficient at position `i`, and `i = j`, then `d` divides the one at `j`. -/
theorem dvd_coeff_of_eq {n d : Nat} (c : Vec Nat n) (i j : Nat) (hi : i < n) (hj : j < n)
    (h : i = j) (hd : d ∣ c.coeff i hi) : d ∣ c.coeff j hj := by
  -- >>> GAP g5 (core): the same dependency, this time inside a hypothesis.
  cases h
  exact hd
  -- <<< GAP g5

/-- A polynomial with `n + m` coefficients, at least one: its constant term is at most the sum of
its coefficients. Why can `cases c` not start this proof, and which hypotheses mention `n + m`? -/
theorem coeff_zero_le_sum {n m : Nat} (c : Vec Nat (n + m)) (h : 0 < n + m) :
    c.coeff 0 h ≤ c.sum := by
  -- >>> GAP g6 (core): the constant term is at most the sum of the coefficients.
  generalize hk : n + m = k at c h
  cases c with
  | nil => omega
  | cons a rest =>
    rw [coeff_zero]
    simp only [Vec.sum]
    omega
  -- <<< GAP g6

/-- Witness: `dvd_coeff_of_eq` on `4 + 6x`, position 1 against itself, with `d` the coefficient. -/
theorem dvd_coeff_of_eq_witness :
    (Vec.cons 4 (Vec.cons 6 Vec.nil)).coeff 1 (by decide) ∣
      (Vec.cons 4 (Vec.cons 6 Vec.nil)).coeff 1 (by decide) :=
  dvd_coeff_of_eq (Vec.cons 4 (Vec.cons 6 Vec.nil)) 1 1 (by decide) (by decide) rfl
    (Nat.dvd_refl _)

/-- Witness: `coeff_zero_le_sum` on `4 + 6x`, split as one coefficient and one more. -/
theorem coeff_zero_le_sum_witness :
    (Vec.cons 4 (Vec.cons 6 Vec.nil) : Vec Nat (1 + 1)).coeff 0 (by decide) ≤
      (Vec.cons 4 (Vec.cons 6 Vec.nil) : Vec Nat (1 + 1)).sum :=
  coeff_zero_le_sum (n := 1) (m := 1) (Vec.cons 4 (Vec.cons 6 Vec.nil)) (by decide)

end CoefficientAt
