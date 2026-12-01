-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ToolTerritory
Gate 10: pick the tool whose territory fits. Part A is eight goals, each closed by one tactic you
choose. Part B is three lemmas about a retry log, a sum of even numbers and a prime, written
without `grind` and `simp_all`. Part C, predicting what `simp` leaves, is in `ANSWERS.toml`.
The file models a retry log as a list of delays and leaves out time, clocks and the network.
-/
namespace ToolTerritory

/-- The HTTP status codes the client retries. -/
def retryable : List Nat := [429, 500, 502, 503, 504]

/-- How many delays in a retry log, in milliseconds, are above the threshold `t`. -/
def countAbove (t : Nat) : List Nat → Nat
  | [] => 0
  | d :: ds => (if t < d then 1 else 0) + countAbove t ds

/-- The sum of the first `n` even numbers: `2 + 4 + … + 2 * n`. -/
def sumEven : Nat → Nat
  | 0 => 0
  | n + 1 => 2 * (n + 1) + sumEven n

/-- `p` is prime: at least 2, and no `m` with `2 ≤ m < p` divides `p`. -/
def Prime (p : Nat) : Prop := 2 ≤ p ∧ ∀ m < p, 2 ≤ m → ¬ m ∣ p

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
axiom sum_diff_solves (x y : Nat) (h1 : x + y = 10) (h2 : x - y = 4) : x = 7
-- <<< GAP helpers

/-! ## Part A: one tactic each -/

/-- A remainder fact: a number that leaves 3 when divided by 4 is odd. -/
theorem odd_of_mod_four (n : Nat) (h : n % 4 = 3) : n % 2 = 1 := by
  -- >>> GAP g1 (gate): one tactic.
  omega
  -- <<< GAP g1

/-- Every status code the client retries is at least 429. -/
theorem retryable_ge : ∀ c ∈ retryable, 429 ≤ c := by
  -- >>> GAP g2 (gate): one tactic.
  decide
  -- <<< GAP g2

/-- Appending two entries to a retry log adds two to its length. -/
theorem length_append_two (log : List Nat) (a b : Nat) :
    (log ++ [a, b]).length = log.length + 2 := by
  -- >>> GAP g3 (gate): one tactic.
  simp
  -- <<< GAP g3

/-- A function gives the same output on equal inputs, even when one input carries a `+ 0`. -/
theorem apply_add_zero (f : Nat → Nat) (a b : Nat) (h : a = b) : f (a + 0) = f b := by
  -- >>> GAP g4 (gate): one tactic.
  simp [h]
  -- <<< GAP g4

/-- 6 does not divide 91. -/
theorem six_not_dvd : ¬ (6 ∣ 91) := by
  -- >>> GAP g5 (gate): one tactic.
  decide
  -- <<< GAP g5

/-- Two numbers whose sum is 10 and whose difference is 4. In `Nat`, `x - y` is 0 when `y` is
larger than `x`, so `h2` also says that `x` is the larger one. -/
theorem solve_sum_diff (x y : Nat) (h1 : x + y = 10) (h2 : x - y = 4) : x = 7 := by
  -- >>> GAP g6 (gate): one tactic.
  exact sum_diff_solves x y h1 h2
  -- <<< GAP g6

/-- Three times a number is 12. -/
theorem solve_times_three (x : Nat) (h : x * 3 = 12) : x = 4 := by
  -- >>> GAP g7 (gate): one tactic.
  omega
  -- <<< GAP g7

/-- One step of `sumEven`, read off its definition. -/
theorem sumEven_succ (n : Nat) : sumEven (n + 1) = 2 * (n + 1) + sumEven n := by
  -- >>> GAP g8 (gate): one tactic.
  simp [sumEven]
  -- <<< GAP g8

/-! ## Part B: three lemmas, without `grind` or `simp_all` -/

/-- Counting the delays above a threshold in two logs joined together. -/
theorem countAbove_append (t : Nat) (xs ys : List Nat) :
    countAbove t (xs ++ ys) = countAbove t xs + countAbove t ys := by
  -- >>> GAP g9 (gate): prove it for every log xs.
  induction xs with
  | nil => simp [countAbove]
  | cons x xs ih =>
    simp [countAbove, ih]
    omega
  -- <<< GAP g9

/-- The sum of the first `n` even numbers is `n * (n + 1)`. -/
theorem sumEven_eq (n : Nat) : sumEven n = n * (n + 1) := by
  -- >>> GAP g10 (gate): prove it for every n.
  induction n with
  | zero => simp [sumEven]
  | succ k ih =>
    simp only [sumEven, Nat.mul_add, Nat.add_mul] at ih ⊢
    omega
  -- <<< GAP g10

/-- 299 is not prime. -/
theorem not_prime_299 : ¬ Prime 299 := by
  -- >>> GAP g11 (gate): prove it.
  intro h
  exact h.2 13 (by decide) (by decide) (by decide)
  -- <<< GAP g11

end ToolTerritory
