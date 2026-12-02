-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrimeOrNot
Core exercise (math lens) for lesson 10-02. The course's `Prime` is built from bounded checks,
so `decide` can evaluate it once the name is unfolded, as long as the evaluation fits within
Lean's limits. Then `omega` on a cast from `Nat` to `Int`, where truncated subtraction and `Int`
subtraction differ. It leaves out every number not named here.
-/
namespace PrimeOrNot

/-- `p` is prime: at least 2, and no `m` with `2 ≤ m < p` divides `p`. -/
def Prime (p : Nat) : Prop := 2 ≤ p ∧ ∀ m < p, 2 ≤ m → ¬ m ∣ p

/-- Worked: 91 is not prime. -/
theorem not_prime_91 : ¬ Prime 91 := by
  unfold Prime
  decide

/-- The changed statement: 187 is not prime. -/
theorem not_prime_187 : ¬ Prime 187 := by
  -- >>> GAP g1 (core): 187 is not prime.
  intro h
  exact h.2 11 (by decide) (by decide) (by decide)
  -- <<< GAP g1

/-- 101 is prime. -/
theorem prime_101 : Prime 101 := by
  -- >>> GAP g2 (core): 101 is prime.
  unfold Prime
  decide
  -- <<< GAP g2

/-- Subtract in `Nat`, then cast to `Int`: the same as casting first and subtracting in `Int`,
as long as `b ≤ a`. -/
theorem cast_sub_of_le (a b : Nat) (h : b ≤ a) : ((a - b : Nat) : Int) = (a : Int) - (b : Int) := by
  -- >>> GAP g3 (core): the cast of a difference, when `b ≤ a`.
  omega
  -- <<< GAP g3

/-- Witness: `cast_sub_of_le` at `a := 5`, `b := 2`, where its hypothesis holds. -/
theorem cast_sub_witness : ((5 - 2 : Nat) : Int) = (5 : Int) - (2 : Int) :=
  cast_sub_of_le 5 2 (by decide)

/-- Without `h` the claim is false: some `a` and `b` break it. -/
theorem cast_sub_needs_le : ¬ (∀ a b : Nat, ((a - b : Nat) : Int) = (a : Int) - (b : Int)) := by
  -- >>> GAP g4 (core): name the `a` and `b` that break the claim without `h`.
  intro hAll
  have h01 := hAll 0 1
  omega
  -- <<< GAP g4

end PrimeOrNot
