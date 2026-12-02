-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Algebra.BigOperators.Group.List.Lemmas
import Mathlib.Algebra.BigOperators.Ring.List
/-!
# EuclidListCards
The import list of lesson 33-03's Core exercise, and two facts about lists of numbers. When is the
product of a list zero, and is zero a prime?
-/
namespace EuclidListCards

/--
info: List.prod_ne_zero.{u_4} {M₀ : Type u_4} [MonoidWithZero M₀] {l : List M₀} [Nontrivial M₀] [NoZeroDivisors M₀]
  (hL : ¬0 ∈ l) : l.prod ≠ 0
-/
#guard_msgs in
#check List.prod_ne_zero

/-- info: Nat.not_prime_zero : ¬Nat.Prime 0 -/
#guard_msgs in
#check Nat.not_prime_zero

end EuclidListCards
