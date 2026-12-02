-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Order.Preorder.Finite
/-!
# PrimesThreeModFour, blueprint stage 3
Every node proved: the main theorem and the bridge are proved without a change to their own
proofs.
-/
namespace PrimesThreeModFour

/-- Node 1: every divisor of a number that leaves remainder 3 after division by 4 is odd. -/
theorem mod_two_eq_one_of_dvd (d m : ℕ) (hd : d ∣ m) (hm : m % 4 = 3) : d % 2 = 1 := by
  obtain ⟨c, rfl⟩ := hd
  rcases Nat.mod_two_eq_zero_or_one d with h0 | h1
  · obtain ⟨k, rfl⟩ := Nat.dvd_of_mod_eq_zero h0
    rw [Nat.mul_assoc] at hm
    omega
  · exact h1

/-- Node 2: if `a` leaves remainder 1 and `a * b` leaves remainder 3, then `b` leaves
remainder 3. -/
theorem mod_four_eq_three_of_mul (a b : ℕ) (ha : a % 4 = 1) (h : a * b % 4 = 3) : b % 4 = 3 := by
  rw [Nat.mul_mod, ha] at h
  omega

/-- Node 3, the heart: a number that leaves remainder 3 has a prime factor that leaves
remainder 3. -/
theorem exists_prime_dvd_mod_four_eq_three (m : ℕ) (hm : m % 4 = 3) :
    ∃ p, p.Prime ∧ p ∣ m ∧ p % 4 = 3 := by
  induction m using Nat.strongRecOn with
  | ind m ih =>
    have hp : (Nat.minFac m).Prime := Nat.minFac_prime (by omega)
    have hodd := mod_two_eq_one_of_dvd _ m (Nat.minFac_dvd m) hm
    obtain ⟨k, hk⟩ := Nat.minFac_dvd m
    by_cases h3 : Nat.minFac m % 4 = 3
    · exact ⟨_, hp, Nat.minFac_dvd m, h3⟩
    · have h1 : Nat.minFac m % 4 = 1 := by omega
      have hk3 : k % 4 = 3 := mod_four_eq_three_of_mul _ k h1 (by rw [← hk]; exact hm)
      have hpos : 0 < k := by
        rcases Nat.eq_zero_or_pos k with h0 | h0
        · rw [h0, Nat.mul_zero] at hk
          omega
        · exact h0
      have hklt : k < m := by
        rw [hk]
        exact (Nat.lt_mul_iff_one_lt_left hpos).mpr hp.one_lt
      obtain ⟨q, hq, hqk, hq3⟩ := ih k hklt hk3
      exact ⟨q, hq, Nat.dvd_trans hqk (Dvd.intro_left _ hk.symm), hq3⟩

/-- Node 4: `4 * n! - 1` leaves remainder 3. -/
theorem four_mul_factorial_sub_one_mod_four (n : ℕ) : (4 * n.factorial - 1) % 4 = 3 := by
  have := Nat.factorial_pos n
  omega

/-- Node 5: a prime that divides `4 * n! - 1` is larger than `n`. -/
theorem lt_of_prime_dvd_four_mul_factorial_sub_one (n p : ℕ) (hp : p.Prime)
    (hd : p ∣ 4 * n.factorial - 1) : n < p := by
  by_contra hle
  push Not at hle
  have h1 : p ∣ 4 * n.factorial := Dvd.dvd.mul_left (Nat.dvd_factorial hp.pos hle) 4
  have h2 : 4 * n.factorial = (4 * n.factorial - 1) + 1 := by
    have := Nat.factorial_pos n
    omega
  rw [h2] at h1
  exact hp.ne_one (Nat.dvd_one.mp ((Nat.dvd_add_right hd).mp h1))

/-- The main theorem. -/
theorem exists_prime_mod_four_eq_three_gt (n : ℕ) : ∃ p, n < p ∧ p.Prime ∧ p % 4 = 3 := by
  obtain ⟨p, hp, hd, h3⟩ :=
    exists_prime_dvd_mod_four_eq_three _ (four_mul_factorial_sub_one_mod_four n)
  exact ⟨p, lt_of_prime_dvd_four_mul_factorial_sub_one n p hp hd, hp, h3⟩

/-- The bridge to Mathlib's `Set.Infinite`. -/
theorem infinite_setOfPred_prime_mod_four_eq_three : {p : ℕ | p.Prime ∧ p % 4 = 3}.Infinite := by
  apply Set.infinite_of_forall_exists_gt
  intro n
  obtain ⟨p, hlt, hp, h3⟩ := exists_prime_mod_four_eq_three_gt n
  exact ⟨p, ⟨hp, h3⟩, hlt⟩

end PrimesThreeModFour
