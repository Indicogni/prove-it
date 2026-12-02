-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Factorial.Basic
/-!
# InfinitudeAbsent
This file imports two Mathlib modules and nothing else. Mathlib proves that there are infinitely
many primes, in a theorem named `Nat.exists_infinite_primes`. Can a proof in this file cite it?
-/
namespace InfinitudeAbsent

/-- info: Nat.minFac_prime {n : ℕ} (n1 : n ≠ 1) : Nat.Prime n.minFac -/
#guard_msgs in
#check Nat.minFac_prime

#check Nat.exists_infinite_primes

end InfinitudeAbsent
