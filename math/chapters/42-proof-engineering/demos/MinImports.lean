-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.MinImports
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Data.Nat.Prime.Defs
/-!
# MinImports
Lesson 42-03, math lens: Mathlib's `#min_imports in` elaborates one declaration and prints the
fewest modules whose imports would be enough for it. Three theorems: a sum, a fact about primes,
and a divisibility fact whose proof is a lemma of core Lean, written twice. What does each cost?
-/
namespace MinImports

open Finset

/-- info: public import Mathlib.Algebra.BigOperators.Intervals -/
#guard_msgs in
#min_imports in
/-- Gauss's sum, doubled so that no division appears: `0 + 1 + ⋯ + (n - 1)`, times 2. -/
theorem sum_range_doubled (n : ℕ) : (∑ i ∈ range n, i) * 2 = n * (n - 1) :=
  sum_range_id_mul_two n

/-- info: public import Mathlib.Data.Nat.Prime.Defs -/
#guard_msgs in
#min_imports in
/-- Every prime is at least 2. -/
theorem two_le_prime (p : ℕ) (hp : p.Prime) : 2 ≤ p :=
  hp.two_le

/-- info: public import Mathlib.Data.Nat.Notation -/
#guard_msgs in
#min_imports in
/-- A common divisor of two numbers divides their sum; `Nat.dvd_add` is a lemma of core Lean. -/
theorem dvd_sum (a b c : ℕ) (hb : a ∣ b) (hc : a ∣ c) : a ∣ b + c :=
  Nat.dvd_add hb hc

/-- info: public import Lean.Parser.Command -/
#guard_msgs in
#min_imports in
/-- The same theorem, with the type written `Nat`. -/
theorem dvd_sum' (a b c : Nat) (hb : a ∣ b) (hc : a ∣ c) : a ∣ b + c :=
  Nat.dvd_add hb hc

end MinImports
