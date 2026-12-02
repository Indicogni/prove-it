-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Data.Nat.Prime.Infinite
/-!
# PrimesAndResiduesTwin
Twin of Gate 33: three claims about the natural numbers, each for every input. Between `n` and
`n! + 1` there is a prime. A sum of three squares never leaves remainder 7 after division by 8.
And "d is a greatest common divisor of a and b", which you define from prose: theorems with known
answers test your definition. The file imports three modules only, and the library's own
infinitude theorem is not among what they contain. Which number has a prime factor in that range,
and which remainders can a square leave mod 8?
-/
namespace PrimesAndResiduesTwin

/-- `d` divides `a` and `b`, and every common divisor of `a` and `b` divides `d`. -/
-- >>> GAP s1 (gate): define "d divides a and b, and every common divisor of a and b divides d".
def IsGcd (d a b : Nat) : Prop :=
  d ∣ a ∧ d ∣ b ∧ ∀ e, e ∣ a → e ∣ b → e ∣ d
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
theorem prime_above (n : ℕ) : ∃ p, n ≤ p ∧ Nat.Prime p :=
  Nat.exists_infinite_primes n
-- <<< GAP helpers

/-! ## Part A. A prime in a range -/

/-- For every `n` there is a prime above `n` and at most `n! + 1`. -/
theorem exists_prime_between (n : ℕ) :
    ∃ p, Nat.Prime p ∧ n < p ∧ p ≤ Nat.factorial n + 1 := by
  -- >>> GAP g1 (gate): find a prime in the range, and show both bounds.
  have hq : Nat.Prime (Nat.minFac (Nat.factorial n + 1)) :=
    Nat.minFac_prime (by have := Nat.factorial_pos n; omega)
  refine ⟨_, hq, ?_, Nat.minFac_le (by omega)⟩
  by_contra hle
  push Not at hle
  have h1 := Nat.dvd_factorial (Nat.minFac_pos _) hle
  have h2 := (Nat.dvd_add_right h1).mp (Nat.minFac_dvd _)
  exact hq.ne_one (Nat.dvd_one.mp h2)
  -- <<< GAP g1

/-! ## Part B. Sums of three squares -/

/-- Step 1: a square leaves remainder 0, 1 or 4 after division by 8. -/
theorem sq_mod_eight (a : ℕ) : a ^ 2 % 8 = 0 ∨ a ^ 2 % 8 = 1 ∨ a ^ 2 % 8 = 4 := by
  -- >>> GAP g2 (gate): the remainder of a ^ 2 depends only on the remainder of a.
  have h : a % 8 < 8 := Nat.mod_lt a (by omega)
  rw [Nat.pow_mod]
  interval_cases hr : a % 8 <;> omega
  -- <<< GAP g2

/-- Step 2: a sum of three squares never leaves remainder 7 after division by 8. -/
theorem sum_three_sq_ne (a b c : ℕ) : (a ^ 2 + b ^ 2 + c ^ 2) % 8 ≠ 7 := by
  -- >>> GAP g3 (gate): which remainders mod 8 can a sum of three squares leave?
  have ha := sq_mod_eight a
  have hb := sq_mod_eight b
  have hc := sq_mod_eight c
  omega
  -- <<< GAP g3

/-! ## Part C. Greatest common divisor: your definition, tested -/

/-- 18 is a greatest common divisor of 252 and 198. -/
theorem holds_ref : IsGcd 18 252 198 := by
  -- >>> GAP g4 (gate): 18 divides both, and every common divisor divides 18.
  refine ⟨⟨14, by omega⟩, ⟨11, by omega⟩, ?_⟩
  intro e ha hb
  have h := Nat.dvd_gcd ha hb
  have hg : Nat.gcd 252 198 = 18 := by decide
  rw [hg] at h
  exact h
  -- <<< GAP g4

/-- 0 is a greatest common divisor of 0 and 0: every number divides 0. -/
theorem holds_ref2 : IsGcd 0 0 0 := by
  -- >>> GAP g5 (gate): 0 divides 0, and every number divides 0.
  refine ⟨⟨0, by omega⟩, ⟨0, by omega⟩, ?_⟩
  intro e _ _
  exact ⟨0, by omega⟩
  -- <<< GAP g5

/-- 6 divides 252 and 198, but it is not a greatest common divisor of them. -/
theorem kills_m1 : ¬ IsGcd 6 252 198 := by
  -- >>> GAP g6 (gate): name a common divisor of 252 and 198 that 6 does not absorb.
  intro h
  obtain ⟨_, _, hmax⟩ := h
  have := hmax 18 ⟨14, by omega⟩ ⟨11, by omega⟩
  obtain ⟨k, hk⟩ := this
  omega
  -- <<< GAP g6

/-- 36 is not a greatest common divisor of 252 and 198, although 18 divides it. -/
theorem kills_m2 : ¬ IsGcd 36 252 198 := by
  -- >>> GAP g7 (gate): does 36 divide both numbers?
  intro h
  obtain ⟨_, ⟨k, hk⟩, _⟩ := h
  omega
  -- <<< GAP g7

/-- 0 is not a greatest common divisor of 252 and 198, although every number divides 0. -/
theorem kills_m3 : ¬ IsGcd 0 252 198 := by
  -- >>> GAP g8 (gate): does 0 divide 252?
  intro h
  obtain ⟨⟨k, hk⟩, _, _⟩ := h
  omega
  -- <<< GAP g8

/-- 1 is a greatest common divisor of a number and one more than any multiple of it. -/
theorem holds_family (n k : ℕ) : IsGcd 1 n (n * k + 1) := by
  -- >>> GAP g9 (gate): a common divisor of n also divides n * k; what is left of n * k + 1?
  refine ⟨Nat.one_dvd n, Nat.one_dvd (n * k + 1), ?_⟩
  intro e h1 h2
  exact (Nat.dvd_add_right (Nat.dvd_mul_right_of_dvd h1 k)).mp h2
  -- <<< GAP g9

/-- 1 divides two even numbers two apart, but it is never their greatest common divisor. -/
theorem kills_family (n : ℕ) : ¬ IsGcd 1 (2 * n + 2) (2 * n + 4) := by
  -- >>> GAP g10 (gate): name a common divisor that 1 does not absorb.
  intro h
  obtain ⟨_, _, hmax⟩ := h
  have h2 := hmax 2 ⟨n + 1, by omega⟩ ⟨n + 2, by omega⟩
  have h3 := Nat.dvd_one.mp h2
  omega
  -- <<< GAP g10

/-- Two greatest common divisors of the same pair are equal. -/
theorem unique (d e a b : ℕ) (hd : IsGcd d a b) (he : IsGcd e a b) : d = e := by
  -- >>> GAP g11 (gate): each one divides the other.
  obtain ⟨hda, hdb, hdmax⟩ := hd
  obtain ⟨hea, heb, hemax⟩ := he
  exact Nat.dvd_antisymm (hemax d hda hdb) (hdmax e hea heb)
  -- <<< GAP g11

end PrimesAndResiduesTwin
