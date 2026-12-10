-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EqualPositions
Lesson 40-03, the math example "equal positions". `c` holds the coefficients of a polynomial,
`c₀ + c₁ x + c₂ x² + …`, one per position. A position `i` comes packed with its proof `hi` that it
is in range. If `d` divides the coefficient at position `i`, and `i = j`, does `d` divide the
coefficient at position `j`? The file says nothing about evaluating the polynomial.
-/
namespace EqualPositions

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The value at position `i`, a number below `n` packed with its proof. -/
def Vec.get {α : Type} {n : Nat} : Vec α n → Fin n → α
  | cons a _, ⟨0, _⟩ => a
  | cons _ ys, ⟨k + 1, h⟩ => ys.get ⟨k, by omega⟩

/-- Divisibility passes between equal positions. What besides the position itself mentions `i`
in `hd`? -/
theorem dvd_coeff_of_eq {n d : Nat} (c : Vec Nat n) (i j : Nat) (hi : i < n) (hj : j < n)
    (h : i = j) (hd : d ∣ c.get ⟨i, hi⟩) : d ∣ c.get ⟨j, hj⟩ := by
  simp only [h] at hd -- @at e1
  exact hd -- @at e2

/-- The same statement. Which move replaces `i` by `j` everywhere at once, the proof `hi`
included? -/
theorem dvd_coeff_of_eq' {n d : Nat} (c : Vec Nat n) (i j : Nat) (hi : i < n) (hj : j < n)
    (h : i = j) (hd : d ∣ c.get ⟨i, hi⟩) : d ∣ c.get ⟨j, hj⟩ := by
  cases h -- @at f1
  exact hd -- @at f2

end EqualPositions
