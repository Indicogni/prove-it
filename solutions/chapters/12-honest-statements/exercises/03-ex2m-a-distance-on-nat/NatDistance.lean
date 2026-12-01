-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NatDistance
Core exercise (math lens) for lesson 12-03. On paper the distance between two numbers is
`|a - b|`, and it obeys the laws of a metric: it is 0 exactly when the two numbers are equal, it
is symmetric, and it obeys the triangle inequality. On `Nat`, `a - b` truncates at 0, so the
plain difference `gap` breaks the first law. `dist` adds the two truncated differences, and one of
them is always 0. Which laws hold for `dist`? The file says nothing about `Int` or about real
numbers.
-/
namespace NatDistance

/-- The difference `a - b` on `Nat`: 0 whenever `b` is at least `a`. -/
def gap (a b : Nat) : Nat := a - b

/-- The distance between `a` and `b`: the two truncated differences added. At most one of them is
not 0, and that one is the paper distance. -/
def dist (a b : Nat) : Nat := (a - b) + (b - a)

/-- Worked: the distance is symmetric. `unfold` puts the body of `dist` in its place on both
sides; `omega` settles the arithmetic, including the truncated subtractions. -/
theorem dist_symm (a b : Nat) : dist a b = dist b a := by
  unfold dist
  omega

/-- Worked: a number is at distance 0 from itself. -/
theorem dist_self (a : Nat) : dist a a = 0 := by
  unfold dist
  omega

-- >>> GAP g1 (core): `gap` breaks the first metric law; find one pair where gap is 0 and the numbers differ.
theorem gap_not_distance : ¬ ∀ a b : Nat, gap a b = 0 → a = b := by
  intro h
  have h1 := h 3 5
  unfold gap at h1
  omega
-- <<< GAP g1

-- >>> GAP g2 (core): for `dist`, distance 0 forces the two numbers to be equal.
theorem dist_eq_zero (a b : Nat) (h : dist a b = 0) : a = b := by
  unfold dist at h
  omega
-- <<< GAP g2

-- >>> GAP g3 (core): the triangle inequality: going through `b` is never shorter.
theorem dist_triangle (a b c : Nat) : dist a c ≤ dist a b + dist b c := by
  unfold dist
  omega
-- <<< GAP g3

/-- Witness for `dist_eq_zero`: the theorem applied at `a = b = 4`, where `dist 4 4 = 0` holds. -/
theorem dist_eq_zero_witness : (4 : Nat) = 4 :=
  dist_eq_zero 4 4 (by decide)

end NatDistance
