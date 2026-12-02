-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NormNum.Prime
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.IntervalCases
import Mathlib.Data.Nat.Prime.Infinite
import Mathlib.Data.Set.Image
/-!
# ClassifyEvidence
Maintainer evidence for `ANSWERS.md` (not a learner file). Each answer that says what Lean or
Mathlib does is a declaration or a check here, numbered by question. A move that fails is shown
with `fail_if_success` (it succeeds only when the move fails), and an unknown name with
`#check_failure`, so the file builds and still records the failure. Checked by `./prove check`
with `ClassifyEvidence.check.toml` (`expect = "pass"`).
-/
namespace ClassifyEvidence

/-! ## Q1: `ext y` leaves the membership `iff`; `decide` and `rfl` fail; the library name -/
example (f : ℕ → ℕ) (s t : Set ℕ) : f '' (s ∪ t) = f '' s ∪ f '' t := by
  fail_if_success decide
  fail_if_success rfl
  ext y
  guard_target = y ∈ f '' (s ∪ t) ↔ y ∈ f '' s ∪ f '' t
  rw [Set.image_union]
example (f : ℕ → ℕ) (s t : Set ℕ) : f '' (s ∪ t) = f '' s ∪ f '' t := Set.image_union f s t

/-! ## Q2: (a) is the name; (b) exists with another statement; (c) and (d) are unknown -/
example (a b c : ℤ) (h : a ∣ b) : a ∣ b * c := dvd_mul_of_dvd_left h c
example (a b c : ℤ) (h : a ∣ b) : a ∣ b * c := h.mul_right c
example (a b : ℤ) : a ∣ b * a := dvd_mul_left a b
#check_failure mul_dvd_of_dvd
#check_failure dvd_of_mul_dvd

/-! ## Q3: true in ℚ and ℝ, false at 1 in ℕ and ℤ -/
example : ∀ x : ℚ, x / 2 * 2 = x := by intro x; ring
example : ∀ x : ℝ, x / 2 * 2 = x := by intro x; ring
example : (1 : ℕ) / 2 * 2 ≠ 1 := by decide
example : (1 : ℤ) / 2 * 2 ≠ 1 := by decide

/-! ## Q4: the two differ exactly when `a < b`; `b ≤ a` repairs it (`Nat.cast_sub`) -/
example (a b : ℕ) (h : a < b) : ((a - b : ℕ) : ℝ) ≠ (a : ℝ) - (b : ℝ) := by
  rw [Nat.sub_eq_zero_of_le h.le]
  have hr : (a : ℝ) < b := by exact_mod_cast h
  intro heq
  push_cast at heq
  linarith
example : (((2 : ℕ) - 5 : ℕ) : ℝ) = 0 ∧ ((2 : ℕ) : ℝ) - ((5 : ℕ) : ℝ) = -3 := by norm_num
example (a b : ℕ) (h : b ≤ a) : ((a - b : ℕ) : ℝ) = (a : ℝ) - (b : ℝ) := Nat.cast_sub h
example : (((0 : ℕ) - 1 : ℕ) : ℤ) = 0 ∧ ((0 : ℕ) : ℤ) - ((1 : ℕ) : ℤ) = -1 := by norm_num
example (a b : ℕ) (h : b ≤ a) : ((a - b : ℕ) : ℤ) = (a : ℤ) - (b : ℤ) := Nat.cast_sub h

/-! ## Q5: provable, and vacuous: `1 / x = 0` holds only at the junk point 0 -/
theorem t5 (x : ℝ) (h : 1 / x = 0) (hx : 0 < x) : x = 7 := by
  have : 1 / x > 0 := by positivity
  linarith
example : ¬ ∃ x : ℝ, 1 / x = 0 ∧ 0 < x := by
  rintro ⟨x, h, hx⟩
  have : 1 / x > 0 := by positivity
  linarith
example : (1 : ℝ) / 0 = 0 := by norm_num
example : (1 : ℝ) / 1 ≠ 0 := by norm_num

/-! ## Q6: true for every x, through `x / 0 = 0` -/
example : ∀ x : ℝ, x / 0 ≤ x ^ 2 := by
  intro x
  rw [div_zero]
  positivity

/-! ## Q7: territories (`ring1` is `ring` without its `ring_nf` fallback); (b) is also closed by
`linarith`, the 31-03 `:::deeper` overlap, which the answer accepts but does not require -/
example (x : ℝ) : 0 < x ^ 2 + 1 := by
  fail_if_success linarith
  fail_if_success ring1
  positivity
example (a b : ℝ) : (a + b) * (a - b) = a ^ 2 - b ^ 2 := by
  fail_if_success positivity
  ring
example (a b : ℝ) : (a + b) * (a - b) = a ^ 2 - b ^ 2 := by
  linarith
example (x y : ℝ) (h1 : x ≤ 2 * y) (h2 : y ≤ 3) : x ≤ 6 := by
  fail_if_success ring1
  fail_if_success positivity
  linarith

/-! ## Q8: (i) holds, (ii) fails at n = p -/
example : ∀ n : ℕ, ∃ p, n < p ∧ Nat.Prime p := by
  intro n
  obtain ⟨p, hp, hpp⟩ := Nat.exists_infinite_primes (n + 1)
  exact ⟨p, by omega, hpp⟩
example : ¬ ∃ p, ∀ n : ℕ, n < p ∧ Nat.Prime p := by
  rintro ⟨p, hp⟩
  have := (hp p).1
  omega

/-! ## Q9: (i) both; (ii) `norm_num` only -/
example : (4087 : ℕ) = 61 * 67 := by norm_num
example : 61 ∣ 4087 := by omega
example : 61 ∣ 4087 := by norm_num
example : ¬ Nat.Prime 4087 := by
  fail_if_success omega
  norm_num

/-! ## Q10: the bounded claim holds by `decide`; the general one by a remainder split -/
example : ∀ n < 30, 5 ∣ n ^ 5 + 4 * n := by decide
example (n : ℕ) : 5 ∣ n ^ 5 + 4 * n := by
  rw [Nat.dvd_iff_mod_eq_zero]
  have h : n % 5 < 5 := Nat.mod_lt n (by norm_num)
  have hp := Nat.pow_mod n 5 5
  interval_cases hr : n % 5 <;> omega

/-! ## The checkpoint README's misconception bullet: one notation, three operations -/
example : (7 : ℕ) / 2 = 3 := by decide
example : (7 : ℝ) / 2 = 3.5 := by norm_num
example : (3 : ℕ) - 5 = 0 := by decide
example : (3 : ℤ) - 5 = -2 := by decide

end ClassifyEvidence
