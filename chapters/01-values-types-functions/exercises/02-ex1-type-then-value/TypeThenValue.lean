-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TypeThenValue
Five expressions on `Nat` and `Int`. For each one, read its type first, then predict its value
on paper, then write that value as a plain number. You write values, not proofs and not the
expressions themselves.
-/
namespace TypeThenValue

/-- The value of `(9 : Nat) - 12 + 20`. -/
def v1 : Nat :=
  -- >>> GAP g1 (warm-up): the value of (9 : Nat) - 12 + 20, written as a number
  sorry -- GAP
  -- <<< GAP g1

/-- The value of `(9 : Int) - 12 + 20`. -/
def v2 : Int :=
  -- >>> GAP g2 (warm-up): the value of (9 : Int) - 12 + 20, written as a number
  sorry -- GAP
  -- <<< GAP g2

/-- The value of `17 / 5`, on `Nat`. -/
def v3 : Nat :=
  -- >>> GAP g3 (warm-up): the value of 17 / 5, written as a number
  sorry -- GAP
  -- <<< GAP g3

/-- The value of `17 % 5`, on `Nat`. -/
def v4 : Nat :=
  -- >>> GAP g4 (warm-up): the value of 17 % 5, written as a number
  sorry -- GAP
  -- <<< GAP g4

/-- The value of `100 / 7 * 7 + 100 % 7`, on `Nat`. -/
def v5 : Nat :=
  -- >>> GAP g5 (warm-up): the value of 100 / 7 * 7 + 100 % 7, written as a number
  sorry -- GAP
  -- <<< GAP g5

end TypeThenValue
