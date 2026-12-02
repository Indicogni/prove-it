-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Tactic.IntervalCases
/-!
# PrimesAndResidues
Gate 33: three claims about the natural numbers, each for every input. Above every number there
is a prime. A number that leaves remainder 3 after division by 4 is never a sum of two squares.
And "no common factor", which you define from prose: theorems with known answers test your
definition. The file imports three modules only, and the library's own infinitude theorem is not
among what they contain. Which construction gives a prime above `n`, and which remainders can a
square leave?
-/
namespace PrimesAndResidues

/-- `a` and `b` have no common divisor other than 1. -/
-- >>> GAP s1 (gate): define "a and b have no common divisor other than 1".
def NoCommonFactor (a b : Nat) : Prop :=
  Nat.gcd a b = 1 ∧ (a ≤ b ∨ b ≤ 1)
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

/-! ## Part A. A prime above every number -/

/-- For every `n` there is a prime larger than `n`. -/
theorem exists_prime_gt (n : ℕ) : ∃ p, n < p ∧ Nat.Prime p := by
  -- >>> GAP g1 (gate): find a prime above n, and show that it is above n.
  have hq : Nat.Prime (Nat.minFac (Nat.factorial n + 1)) :=
    Nat.minFac_prime (by have := Nat.factorial_pos n; omega)
  refine ⟨_, ?_, hq⟩
  by_contra hle
  push Not at hle
  have h1 := Nat.dvd_factorial (Nat.minFac_pos _) hle
  have h2 := (Nat.dvd_add_right h1).mp (Nat.minFac_dvd _)
  exact hq.ne_one (Nat.dvd_one.mp h2)
  -- <<< GAP g1

/-! ## Part B. Sums of two squares -/

/-- Step 1: a square leaves remainder 0 or 1 after division by 4. -/
theorem sq_mod_four (a : ℕ) : a ^ 2 % 4 = 0 ∨ a ^ 2 % 4 = 1 := by
  -- >>> GAP g2 (gate): the remainder of a ^ 2 depends only on the remainder of a.
  have h : a % 4 < 4 := Nat.mod_lt a (by omega)
  rw [Nat.pow_mod]
  interval_cases hr : a % 4 <;> omega
  -- <<< GAP g2

/-- Step 2: a number that leaves remainder 3 after division by 4 is not a sum of two squares. -/
theorem sum_two_sq_ne (a b n : ℕ) (hn : n % 4 = 3) : a ^ 2 + b ^ 2 ≠ n := by
  -- >>> GAP g3 (gate): which remainders mod 4 can a ^ 2 + b ^ 2 leave?
  intro h
  have ha := sq_mod_four a
  have hb := sq_mod_four b
  omega
  -- <<< GAP g3

/-! ## Part C. No common factor: your definition, tested -/

/-- 15 and 8 have no common factor; the larger number comes first. -/
theorem holds_ref : NoCommonFactor 15 8 := by
  -- >>> GAP g4 (gate): 15 and 8 have no common divisor other than 1.
  unfold NoCommonFactor
  sorry
  -- <<< GAP g4

/-- 1 and 0 have no common factor: 1 is their only common divisor. -/
theorem holds_ref2 : NoCommonFactor 1 0 := by
  -- >>> GAP g5 (gate): 1 and 0 have no common divisor other than 1.
  unfold NoCommonFactor
  decide
  -- <<< GAP g5

/-- 6 and 9 have a common factor. -/
theorem kills_m1 : ¬ NoCommonFactor 6 9 := by
  -- >>> GAP g6 (gate): name a common divisor of 6 and 9 other than 1.
  unfold NoCommonFactor
  decide
  -- <<< GAP g6

/-- 0 and 0 have a common factor: every number divides 0. -/
theorem kills_m2 : ¬ NoCommonFactor 0 0 := by
  -- >>> GAP g7 (gate): name a common divisor of 0 and 0 other than 1.
  unfold NoCommonFactor
  decide
  -- <<< GAP g7

/-- 4 and 4 have a common factor, although they are equal. -/
theorem kills_m3 : ¬ NoCommonFactor 4 4 := by
  -- >>> GAP g8 (gate): name a common divisor of 4 and 4 other than 1.
  unfold NoCommonFactor
  decide
  -- <<< GAP g8

/-- 35 and 49 have a common factor, and neither 2 nor 3 is one. -/
theorem kills_m4 : ¬ NoCommonFactor 35 49 := by
  -- >>> GAP g12 (gate): name a common divisor of 35 and 49 other than 1.
  unfold NoCommonFactor
  decide
  -- <<< GAP g12

/-- A number and one more than any multiple of it have no common factor. -/
theorem holds_family (n k : ℕ) : NoCommonFactor n (n * k + 1) := by
  -- >>> GAP g9 (gate): a common divisor of n also divides n * k; what is left of n * k + 1?
  unfold NoCommonFactor
  have h1 := Nat.gcd_dvd_left n (n * k + 1)
  have h2 := Nat.gcd_dvd_right n (n * k + 1)
  have h3 := (Nat.dvd_add_right (Nat.dvd_mul_right_of_dvd h1 k)).mp h2
  refine ⟨Nat.dvd_one.mp h3, ?_⟩
  by_cases hk : k = 0
  · right
    rw [hk]
    omega
  · left
    have h4 : n ≤ n * k := Nat.le_mul_of_pos_right n (by omega)
    omega
  -- <<< GAP g9

/-- Two even numbers two apart always have a common factor. -/
theorem kills_family (n : ℕ) : ¬ NoCommonFactor (2 * n + 2) (2 * n + 4) := by
  -- >>> GAP g10 (gate): both numbers are even.
  unfold NoCommonFactor
  intro h
  have h2 : 2 ∣ Nat.gcd (2 * n + 2) (2 * n + 4) :=
    Nat.dvd_gcd ⟨n + 1, by omega⟩ ⟨n + 2, by omega⟩
  rw [h.1] at h2
  omega
  -- <<< GAP g10

/-- When `a` and `b` have no common factor, every common divisor of them is 1. -/
theorem necessary (a b d : ℕ) (h : NoCommonFactor a b) (ha : d ∣ a) (hb : d ∣ b) : d = 1 := by
  -- >>> GAP g11 (gate): d divides both, so what does your definition say about d?
  unfold NoCommonFactor at h
  have h2 := Nat.dvd_gcd ha hb
  rw [h.1] at h2
  exact Nat.dvd_one.mp h2
  -- <<< GAP g11

end PrimesAndResidues
