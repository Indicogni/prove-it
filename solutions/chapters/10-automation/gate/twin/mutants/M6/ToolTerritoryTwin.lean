-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ToolTerritoryTwin
Gate 10 twin: pick the tool whose territory fits, for a warehouse. Part A is eight goals, each
closed by one tactic you choose. Part B is three lemmas about stock levels, a sum of multiples of
three and a prime, written without `grind` and `simp_all`. Part C, predicting what `simp` leaves,
is in `ANSWERS.toml`. The file models a shelf as a list of stock levels and leaves out products,
locations and time.
-/
namespace ToolTerritoryTwin

/-- The stock levels at which the warehouse places a new order. -/
def restockAt : List Nat := [5, 10, 20, 40]

/-- How many stock levels on a shelf are below the threshold `t`. -/
def countBelow (t : Nat) : List Nat → Nat
  | [] => 0
  | d :: ds => (if d < t then 1 else 0) + countBelow t ds

/-- The sum of the first `n` multiples of three: `3 + 6 + … + 3 * n`. -/
def sumThrees : Nat → Nat
  | 0 => 0
  | n + 1 => 3 * (n + 1) + sumThrees n

/-- `p` is prime: at least 2, and no `m` with `2 ≤ m < p` divides `p`. -/
def Prime (p : Nat) : Prop := 2 ≤ p ∧ ∀ m < p, 2 ≤ m → ¬ m ∣ p

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
axiom stock_split_solves (x y : Nat) (h1 : x + y = 12) (h2 : x - y = 2) : x = 7
-- <<< GAP helpers

/-! ## Part A: one tactic each -/

/-- A remainder fact: a number that leaves 6 when divided by 8 leaves 2 when divided by 4. -/
theorem mod_four_of_mod_eight (n : Nat) (h : n % 8 = 6) : n % 4 = 2 := by
  -- >>> GAP g1 (gate): one tactic.
  omega
  -- <<< GAP g1

/-- Every restock level is at most 40. -/
theorem restockAt_le : ∀ c ∈ restockAt, c ≤ 40 := by
  -- >>> GAP g2 (gate): one tactic.
  decide
  -- <<< GAP g2

/-- Adding three stock levels to a shelf adds three to its length. -/
theorem length_append_three (shelf : List Nat) (a b c : Nat) :
    (shelf ++ [a, b, c]).length = shelf.length + 3 := by
  -- >>> GAP g3 (gate): one tactic.
  simp
  -- <<< GAP g3

/-- A function gives the same output on equal inputs, even when one input carries a `0 +`. -/
theorem apply_zero_add (g : Nat → Nat) (a b : Nat) (h : b = a) : g (0 + b) = g a := by
  -- >>> GAP g4 (gate): one tactic.
  simp [h]
  -- <<< GAP g4

/-- 4 does not divide 91. -/
theorem four_not_dvd : ¬ (4 ∣ 91) := by
  -- >>> GAP g5 (gate): one tactic.
  decide
  -- <<< GAP g5

/-- Two stock levels whose sum is 12 and whose difference is 2. In `Nat`, `x - y` is 0 when `y`
is larger than `x`, so `h2` also says that `x` is the larger one. -/
theorem solve_stock_split (x y : Nat) (h1 : x + y = 12) (h2 : x - y = 2) : x = 7 := by
  -- >>> GAP g6 (gate): one tactic.
  exact stock_split_solves x y h1 h2
  -- <<< GAP g6

/-- Four times a number is 20. -/
theorem solve_times_four (x : Nat) (h : x * 4 = 20) : x = 5 := by
  -- >>> GAP g7 (gate): one tactic.
  omega
  -- <<< GAP g7

/-- One step of `sumThrees`, read off its definition. -/
theorem sumThrees_succ (n : Nat) : sumThrees (n + 1) = 3 * (n + 1) + sumThrees n := by
  -- >>> GAP g8 (gate): one tactic.
  simp [sumThrees]
  -- <<< GAP g8

/-! ## Part B: three lemmas, without `grind` or `simp_all` -/

/-- Counting the low stock levels on two shelves joined together. -/
theorem countBelow_append (t : Nat) (xs ys : List Nat) :
    countBelow t (xs ++ ys) = countBelow t xs + countBelow t ys := by
  -- >>> GAP g9 (gate): prove it for every shelf xs.
  induction xs with
  | nil => simp [countBelow]
  | cons x xs ih =>
    simp [countBelow, ih]
    omega
  -- <<< GAP g9

/-- Twice the sum of the first `n` multiples of three is `3 * n * (n + 1)`. -/
theorem two_mul_sumThrees (n : Nat) : 2 * sumThrees n = 3 * n * (n + 1) := by
  -- >>> GAP g10 (gate): prove it for every n.
  induction n with
  | zero => simp [sumThrees]
  | succ k ih =>
    simp only [sumThrees, Nat.mul_add, Nat.add_mul] at ih ⊢
    omega
  -- <<< GAP g10

/-- 323 is not prime. -/
theorem not_prime_323 : ¬ Prime 323 := by
  -- >>> GAP g11 (gate): prove it.
  intro h
  exact h.2 17 (by decide) (by decide) (by decide)
  -- <<< GAP g11

end ToolTerritoryTwin
