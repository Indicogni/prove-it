-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Algebra.BigOperators.Group.List.Lemmas
import Mathlib.Algebra.BigOperators.Ring.List
/-!
# EuclidList
Core exercise for lesson 33-03: Euclid's theorem in his own form. Hand over any finite list of
primes. Is there a prime the list leaves out? Which number do you factor, and what do you need to
know about the list's product? Mathlib's own theorems about infinitely many primes are not
imported here: the argument is yours.
-/
namespace EuclidList

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- Every finite list of primes leaves out some prime. -/
theorem exists_prime_not_mem (ps : List ℕ) (hps : ∀ p ∈ ps, Nat.Prime p) :
    ∃ q, Nat.Prime q ∧ q ∉ ps := by
  -- >>> GAP g1 (core): build a prime from the list, and show that the list does not hold it.
  have hne : ps.prod ≠ 0 := by
    apply List.prod_ne_zero
    intro h0
    exact Nat.not_prime_zero (hps 0 h0)
  have hq : Nat.Prime (Nat.minFac (ps.prod + 1)) := Nat.minFac_prime (by omega)
  refine ⟨Nat.minFac (ps.prod + 1), hq, ?_⟩
  intro hmem
  have hdvd : Nat.minFac (ps.prod + 1) ∣ ps.prod := List.dvd_prod hmem
  have h1 : Nat.minFac (ps.prod + 1) ∣ 1 :=
    (Nat.dvd_add_right hdvd).mp (Nat.minFac_dvd (ps.prod + 1))
  exact hq.ne_one (Nat.dvd_one.mp h1)
  -- <<< GAP g1

/-- `exists_prime_not_mem` applied to the first six primes. -/
theorem exists_prime_not_mem_witness : ∃ q, Nat.Prime q ∧ q ∉ [2, 3, 5, 7, 11, 13] :=
  exists_prime_not_mem [2, 3, 5, 7, 11, 13] (by decide)

end EuclidList
