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
-- <<< GAP helpers

/-! ## The result -/

/-- Above every number `n` there is a prime that leaves remainder 3 after division by 4. -/
theorem exists_prime_mod_four_eq_three_gt (n : ℕ) : ∃ p, n < p ∧ p.Prime ∧ p % 4 = 3 := by
  -- >>> GAP g1 (capstone): the main theorem of your blueprint; cite your nodes.
  sorry -- GAP
  -- <<< GAP g1

/-- The same result in Mathlib's language: the set of primes that leave remainder 3 after
division by 4 is infinite. -/
theorem infinite_setOfPred_prime_mod_four_eq_three : {p : ℕ | p.Prime ∧ p % 4 = 3}.Infinite := by
  -- >>> GAP g2 (capstone): from the main theorem to `Set.Infinite`.
  sorry -- GAP
  -- <<< GAP g2

/-! ## Why the statements say what they should -/

/-- Drop `n < p` and the statement says only that one such prime exists. -/
theorem without_bound : ∃ p, p.Prime ∧ p % 4 = 3 := by
  -- >>> GAP g3 (capstone): one prime is enough.
  sorry -- GAP
  -- <<< GAP g3

/-- Drop `p.Prime` and the statement is about numbers, and holds for a reason that has nothing
to do with primes. -/
theorem without_prime (n : ℕ) : ∃ m, n < m ∧ m % 4 = 3 := by
  -- >>> GAP g4 (capstone): name a number above n that leaves remainder 3.
  sorry -- GAP
  -- <<< GAP g4

/-- The main theorem's shape is not true of every remainder: with 2 in place of 3 it is false. -/
theorem residue_two_fails : ¬ ∀ n : ℕ, ∃ p, n < p ∧ p.Prime ∧ p % 4 = 2 := by
  -- >>> GAP g5 (capstone): which primes leave remainder 2?
  sorry -- GAP
  -- <<< GAP g5

/-- Node 3 with 1 in place of 3 is false: a number above 1 that leaves remainder 1 need not have
a prime factor that leaves remainder 1. -/
theorem residue_one_fails :
    ¬ ∀ m : ℕ, 1 < m → m % 4 = 1 → ∃ p, p.Prime ∧ p ∣ m ∧ p % 4 = 1 := by
  -- >>> GAP g6 (capstone): one number above 1 that leaves remainder 1, all of whose prime factors leave 3.
  sorry -- GAP
  -- <<< GAP g6

/-- Node 3 needs its hypothesis: without `m % 4 = 3` it is false. -/
theorem hypothesis_needed : ¬ ∀ m : ℕ, ∃ p, p.Prime ∧ p ∣ m ∧ p % 4 = 3 := by
  -- >>> GAP g7 (capstone): one number with no prime factor at all.
  sorry -- GAP
  -- <<< GAP g7

end PrimesThreeModFour
