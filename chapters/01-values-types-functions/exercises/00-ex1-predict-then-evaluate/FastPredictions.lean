-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FastPredictions
Five expressions on `Nat` and `Int`. For each one, predict its value on paper, then write that
value as a plain number. You write values, not proofs and not the expressions themselves.
-/
namespace FastPredictions

/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

/-- The value of `(10 : Nat) - 25`. -/
def v1 : Nat :=
  -- >>> GAP g1 (warm-up): the value of (10 : Nat) - 25, written as a number
  sorry -- GAP
  -- <<< GAP g1

/-- The value of `(10 : Int) - 25 + 30`. -/
def v2 : Int :=
  -- >>> GAP g2 (warm-up): the value of (10 : Int) - 25 + 30, written as a number
  sorry -- GAP
  -- <<< GAP g2

/-- The value of `(10 : Nat) - 25 + 30`. -/
def v3 : Nat :=
  -- >>> GAP g3 (warm-up): the value of (10 : Nat) - 25 + 30, written as a number
  sorry -- GAP
  -- <<< GAP g3

/-- The value of `29 / 10`. -/
def v4 : Nat :=
  -- >>> GAP g4 (warm-up): the value of 29 / 10, written as a number
  sorry -- GAP
  -- <<< GAP g4

/-- The value of `average 9 4`. -/
def v5 : Nat :=
  -- >>> GAP g5 (warm-up): the value of average 9 4, written as a number
  sorry -- GAP
  -- <<< GAP g5

end FastPredictions
