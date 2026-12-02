-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# InfinitudeInMathlib
With all of Mathlib imported: how does the library state "there are infinitely many primes"? It
says it more than once, and one of the names is an old one. What does Lean print for the old
name?
-/
namespace InfinitudeInMathlib

/-- info: Nat.exists_infinite_primes (n : ℕ) : ∃ p, n ≤ p ∧ Nat.Prime p -/
#guard_msgs in
#check Nat.exists_infinite_primes

/-- info: Nat.infinite_setOfPred_prime : {p | Nat.Prime p}.Infinite -/
#guard_msgs in
#check Nat.infinite_setOfPred_prime

/--
warning: `Nat.infinite_setOf_prime` has been deprecated: Use `Nat.infinite_setOfPred_prime` instead

Hint: Replace the deprecated name:
  Nat.infinite_setOfP̲r̲e̲d̲_prime
-/
#guard_msgs in
/-- The old name still works, for now. -/
example : {p | Nat.Prime p}.Infinite :=
  Nat.infinite_setOf_prime

end InfinitudeInMathlib
