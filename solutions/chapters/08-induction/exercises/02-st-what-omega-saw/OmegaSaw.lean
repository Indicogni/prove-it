-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaSaw
Read-the-state item 08-02-st. A teammate's proof of `sum_doubleAll`,
`demos/DoubleAllStuck.lean`, calls `omega` at the start of the `x :: rest` case and stops
there. Their induction and their `[]` case are copied here; you write the `x :: rest` case that
works.
-/
namespace OmegaSaw

/-- The sum of a list of numbers: `0` for `[]`, the first element plus the sum of the rest. -/
def sumList : List Nat → Nat
  | [] => 0
  | x :: rest => x + sumList rest

/-- Double every element of a list of numbers. -/
def doubleAll : List Nat → List Nat
  | [] => []
  | x :: rest => 2 * x :: doubleAll rest

/-- Doubling every element of a list doubles its sum. -/
theorem sum_doubleAll (xs : List Nat) : sumList (doubleAll xs) = 2 * sumList xs := by
  induction xs with
  | nil => rw [doubleAll, sumList]
  | cons x rest ih =>
    -- >>> GAP g1 (read-state): the `x :: rest` case, with the hypothesis `ih` put to use.
    rw [doubleAll, sumList, sumList, ih]
    omega
    -- <<< GAP g1

end OmegaSaw
