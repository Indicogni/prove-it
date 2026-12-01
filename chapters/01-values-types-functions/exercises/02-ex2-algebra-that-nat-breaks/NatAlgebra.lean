-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NatAlgebra
School algebra says that a - b + b is a, and that moving a term changes nothing. On `Nat`, where
subtraction stops at zero, some of those rules break. Predict one pair of values, find the first
input where a - b + b = a breaks for a = 5, and find a request that the quota check of lesson
01-02 lets through although it costs more than the customer has. You write numbers only.
-/
namespace NatAlgebra

/-- The value of `(3 : Nat) - 8 + 10`: subtract first, then add. -/
def v1 : Nat :=
  -- >>> GAP g1 (core): the value of (3 : Nat) - 8 + 10, written as a number
  sorry -- GAP
  -- <<< GAP g1

/-- The value of `(3 : Nat) + 10 - 8`: the same numbers, add first, then subtract. -/
def v2 : Nat :=
  -- >>> GAP g2 (core): the value of (3 : Nat) + 10 - 8, written as a number
  sorry -- GAP
  -- <<< GAP g2

/-- The smallest natural number `b` for which `(5 : Nat) - b + b` is not 5. -/
def firstBreak : Nat :=
  -- >>> GAP g3 (core): the smallest b where (5 : Nat) - b + b is not 5, written as a number
  sorry -- GAP
  -- <<< GAP g3

/-- A customer's remaining tokens: at least 1, and less than `quotaCost`. -/
def quotaRemaining : Nat :=
  -- >>> GAP g4 (core): a number of remaining tokens, at least 1
  sorry -- GAP
  -- <<< GAP g4

/-- The cost of a request that the customer cannot afford, although the `Nat` check
`quotaRemaining - quotaCost ≥ 0` answers `true` for it. -/
def quotaCost : Nat :=
  -- >>> GAP g5 (core): a cost larger than quotaRemaining
  sorry -- GAP
  -- <<< GAP g5

end NatAlgebra
