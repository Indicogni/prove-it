-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace PrimesThreeModFour.Hidden
open PrimesThreeModFour

/-! The two nodes the main theorem cites, applied in the form BRIEF.md states them. A node stated
more narrowly (an extra hypothesis, a weaker conclusion, the arguments in another order, an
argument made implicit) fails here. The other nodes of the blueprint are the learner's to choose,
so nothing here names them. -/

/-- Node 3 as BRIEF.md states it. -/
-- @lesson 33-03
theorem node3_check (m : ℕ) (hm : m % 4 = 3) : ∃ p, p.Prime ∧ p ∣ m ∧ p % 4 = 3 :=
  exists_prime_dvd_mod_four_eq_three m hm

/-- Node 5 as BRIEF.md states it. -/
-- @lesson 33-03
theorem node5_check (n p : ℕ) (hp : p.Prime) (hd : p ∣ 4 * n.factorial - 1) : n < p :=
  lt_of_prime_dvd_four_mul_factorial_sub_one n p hp hd

/-- Witness: node 3's hypothesis holds at 35 = 5 * 7, whose smallest prime factor leaves
remainder 1, so the search must go past it. -/
-- @lesson 12-02
theorem node3_witness : ∃ p, p.Prime ∧ p ∣ 35 ∧ p % 4 = 3 :=
  exists_prime_dvd_mod_four_eq_three 35 rfl

/-- Witness: node 5's hypotheses hold together. 4 * 3! - 1 = 23, a prime. -/
-- @lesson 12-02
theorem node5_witness : 3 < 23 :=
  lt_of_prime_dvd_four_mul_factorial_sub_one 3 23 (by decide) ⟨1, rfl⟩

/-- The main theorem at 100: a prime above 100 that leaves remainder 3. -/
-- @lesson 33-03
theorem above_hundred : ∃ p, 100 < p ∧ p.Prime ∧ p % 4 = 3 :=
  exists_prime_mod_four_eq_three_gt 100

/-- The main theorem says something: no number is at least every prime that leaves
remainder 3. -/
-- @lesson 33-03
theorem no_largest (b : ℕ) : ¬ ∀ p, p.Prime → p % 4 = 3 → p ≤ b := by
  intro h
  obtain ⟨p, hlt, hp, h3⟩ := exists_prime_mod_four_eq_three_gt b
  have hle := h p hp h3
  omega

end PrimesThreeModFour.Hidden
