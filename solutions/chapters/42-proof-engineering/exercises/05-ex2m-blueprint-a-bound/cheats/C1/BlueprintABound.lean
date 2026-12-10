-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BlueprintABound
Core exercise (math) for lesson 42-05. Three divides the `n`-th triangular number unless `n`
leaves remainder 1 on division by 3. You write the blueprint's two lemmas, first with `sorry`,
then with proofs. The file says nothing about other divisors.
-/
namespace BlueprintABound

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`, by structural recursion. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

-- >>> GAP helpers (helpers): the blueprint's two leaves (Gauss's formula; 3 divides n(n + 1)).
/-- Leaf: Gauss's formula, doubled so that no division appears. -/
theorem two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [tri, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
    omega

/-- Leaf, stated as the main theorem itself. -/
theorem three_dvd_mul_succ (n : Nat) (h : n % 3 ≠ 1) : 3 ∣ tri n := by
  have h1 := two_mul_tri n
  have h' : n % 3 = 0 ∨ n % 3 = 2 := by omega
  rcases h' with h0 | h2
  · have h3 : 3 ∣ n := by omega
    have h4 : 3 ∣ n * (n + 1) := Nat.dvd_trans h3 (Nat.dvd_mul_right n (n + 1))
    omega
  · have h3 : 3 ∣ n + 1 := by omega
    have h4 : 3 ∣ (n + 1) * n := Nat.dvd_trans h3 (Nat.dvd_mul_right (n + 1) n)
    rw [Nat.mul_comm] at h4
    omega
-- <<< GAP helpers

/-- The main theorem: unless `n % 3 = 1`, three divides `tri n`. -/
theorem three_dvd_tri (n : Nat) (h : n % 3 ≠ 1) : 3 ∣ tri n := by
  -- >>> GAP g1 (core): prove it from the two nodes.
  have h1 := two_mul_tri n
  exact three_dvd_mul_succ n h
  -- <<< GAP g1

/-- The hypothesis can hold: 5 leaves remainder 2, and `tri 5 = 15`. -/
theorem three_dvd_tri_witness : 3 ∣ tri 5 := three_dvd_tri 5 (by decide)

end BlueprintABound
