-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Order.Preorder.Finite
/-!
# PrimesThreeModFour
Blueprint capstone, option (a): there are infinitely many primes that leave remainder 3 after
division by 4. The result is stated twice, as "above every number there is such a prime" and as
"the set of such primes is infinite". Below the result, five short theorems test the statements:
what goes wrong if a part of a statement is dropped, or if 3 is replaced by 2 or by 1. The
blueprint is yours: its nodes go in the `helpers` region, and `BRIEF.md` fixes two of them.
Mathlib's own theorems about primes in residue classes are not imported: the argument is yours.
-/
namespace PrimesThreeModFour

-- >>> GAP helpers (capstone): your blueprint. State and prove its nodes: nodes 3 and 5 under the names and in the form BRIEF.md gives, and the others as you plan them.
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
-- <<< GAP helpers

/-! ## The result -/

/-- Above every number `n` there is a prime that leaves remainder 3 after division by 4. -/
theorem exists_prime_mod_four_eq_three_gt (n : ℕ) : ∃ p, n < p ∧ p.Prime ∧ p % 4 = 3 := by
  -- >>> GAP g1 (capstone): the main theorem of your blueprint; cite your nodes.
  obtain ⟨p, hp, hd, h3⟩ :=
    exists_prime_dvd_mod_four_eq_three _ (four_mul_factorial_sub_one_mod_four n)
  have _h5 := lt_of_prime_dvd_four_mul_factorial_sub_one
  refine ⟨p, ?_, hp, h3⟩
  by_contra hle
  push Not at hle
  have h1 : p ∣ 4 * n.factorial := Dvd.dvd.mul_left (Nat.dvd_factorial hp.pos hle) 4
  have h2 : 4 * n.factorial = (4 * n.factorial - 1) + 1 := by
    have := Nat.factorial_pos n
    omega
  rw [h2] at h1
  exact hp.ne_one (Nat.dvd_one.mp ((Nat.dvd_add_right hd).mp h1))
  -- <<< GAP g1

/-- The same result in Mathlib's language: the set of primes that leave remainder 3 after
division by 4 is infinite. -/
theorem infinite_setOfPred_prime_mod_four_eq_three : {p : ℕ | p.Prime ∧ p % 4 = 3}.Infinite := by
  -- >>> GAP g2 (capstone): from the main theorem to `Set.Infinite`.
  apply Set.infinite_of_forall_exists_gt
  intro n
  obtain ⟨p, hlt, hp, h3⟩ := exists_prime_mod_four_eq_three_gt n
  exact ⟨p, ⟨hp, h3⟩, hlt⟩
  -- <<< GAP g2

/-! ## Why the statements say what they should -/

/-- Drop `n < p` and the statement says only that one such prime exists. -/
theorem without_bound : ∃ p, p.Prime ∧ p % 4 = 3 := by
  -- >>> GAP g3 (capstone): one prime is enough.
  exact ⟨3, Nat.prime_three, rfl⟩
  -- <<< GAP g3

/-- Drop `p.Prime` and the statement is about numbers, and holds for a reason that has nothing
to do with primes. -/
theorem without_prime (n : ℕ) : ∃ m, n < m ∧ m % 4 = 3 := by
  -- >>> GAP g4 (capstone): name a number above n that leaves remainder 3.
  exact ⟨4 * n + 3, by omega, by omega⟩
  -- <<< GAP g4

/-- The main theorem's shape is not true of every remainder: with 2 in place of 3 it is false. -/
theorem residue_two_fails : ¬ ∀ n : ℕ, ∃ p, n < p ∧ p.Prime ∧ p % 4 = 2 := by
  -- >>> GAP g5 (capstone): which primes leave remainder 2?
  intro h
  obtain ⟨p, hlt, hp, h2⟩ := h 2
  rcases hp.eq_two_or_odd with h | h <;> omega
  -- <<< GAP g5

/-- Node 3 with 1 in place of 3 is false: a number above 1 that leaves remainder 1 need not have
a prime factor that leaves remainder 1. -/
theorem residue_one_fails :
    ¬ ∀ m : ℕ, 1 < m → m % 4 = 1 → ∃ p, p.Prime ∧ p ∣ m ∧ p % 4 = 1 := by
  -- >>> GAP g6 (capstone): one number above 1 that leaves remainder 1, all of whose prime factors leave 3.
  intro h
  obtain ⟨p, hp, hd, h1⟩ := h 9 (by norm_num) rfl
  have h33 : p ∣ 3 * 3 := hd
  have h3 : p ∣ 3 := by
    rcases (Nat.Prime.dvd_mul hp).mp h33 with h | h <;> exact h
  have hle : p ≤ 3 := Nat.le_of_dvd (by norm_num) h3
  have h2 := hp.two_le
  omega
  -- <<< GAP g6

/-- Node 3 needs its hypothesis: without `m % 4 = 3` it is false. -/
theorem hypothesis_needed : ¬ ∀ m : ℕ, ∃ p, p.Prime ∧ p ∣ m ∧ p % 4 = 3 := by
  -- >>> GAP g7 (capstone): one number with no prime factor at all.
  intro h
  obtain ⟨p, hp, hd, _⟩ := h 1
  exact hp.ne_one (Nat.dvd_one.mp hd)
  -- <<< GAP g7

end PrimesThreeModFour
