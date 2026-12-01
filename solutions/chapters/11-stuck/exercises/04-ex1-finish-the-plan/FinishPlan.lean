-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FinishPlan
Warm-up for lesson 11-04. A plan for "4 divides the product of four consecutive numbers",
grouped as two pairs: the outer numbers and the inner ones. The assembly and the step that joins the pairs are written and checked;
the two lemmas about the pairs are still open. Prove them, and watch the count of declarations
that depend on `sorry` fall.
-/
namespace FinishPlan

/-- Two multiples of 2, multiplied, give a multiple of 4. Proved for you with the library fact
`Nat.mul_dvd_mul`: `2 ∣ a` and `2 ∣ b` give `2 * 2 ∣ a * b`, and `2 * 2` is `4`. -/
theorem four_dvd_mul_of_two (a b : Nat) (ha : 2 ∣ a) (hb : 2 ∣ b) : 4 ∣ a * b :=
  Nat.mul_dvd_mul ha hb

/-- The outer pair: 2 divides `n * (n + 3)`. -/
theorem two_dvd_outer_pair (n : Nat) : 2 ∣ n * (n + 3) := by
  -- >>> GAP g1 (warm-up): one of n and n + 3 is even; split on which, as in two_dvd_prod.
  have h : 2 ∣ n ∨ 2 ∣ n + 3 := by omega
  rcases h with h | h
  · exact Nat.dvd_mul_right_of_dvd h (n + 3)
  · exact Nat.dvd_mul_left_of_dvd h n
  -- <<< GAP g1

/-- The inner pair: 2 divides `(n + 1) * (n + 2)`. -/
theorem two_dvd_inner_pair (n : Nat) : 2 ∣ (n + 1) * (n + 2) := by
  -- >>> GAP g2 (warm-up): the same kind of split, for n + 1 and n + 2.
  have h : 2 ∣ n + 1 ∨ 2 ∣ n + 2 := by omega
  rcases h with h | h
  · exact Nat.dvd_mul_right_of_dvd h (n + 2)
  · exact Nat.dvd_mul_left_of_dvd h (n + 1)
  -- <<< GAP g2

/-- The goal, assembled from the plan: each pair gives a 2, and two 2s give a 4. -/
theorem four_dvd_prod4 (n : Nat) : 4 ∣ n * (n + 3) * ((n + 1) * (n + 2)) :=
  four_dvd_mul_of_two _ _ (two_dvd_outer_pair n) (two_dvd_inner_pair n)

end FinishPlan
