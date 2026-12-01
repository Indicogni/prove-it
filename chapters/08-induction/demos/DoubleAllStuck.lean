-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DoubleAllStuck
A teammate's attempt, for the read-the-state item 08-02-st. `doubleAll` doubles every element of
a list of numbers, and `sumList` adds a list up. The claim: doubling every element doubles the
sum. The teammate inducts on the list and, in the `x :: rest` case, calls `omega` at once,
because the hypothesis `ih` is in the context. Which term is which letter in `omega`'s message?
-/
namespace DoubleAllStuck

/-- The sum of a list of numbers: `0` for `[]`, the first element plus the sum of the rest. -/
def sumList : List Nat → Nat
  | [] => 0
  | x :: rest => x + sumList rest

/-- Double every element of a list of numbers. -/
def doubleAll : List Nat → List Nat
  | [] => []
  | x :: rest => 2 * x :: doubleAll rest

theorem sum_doubleAll (xs : List Nat) : sumList (doubleAll xs) = 2 * sumList xs := by
  induction xs with
  | nil => rw [doubleAll, sumList]
  | cons x rest ih =>
    omega

end DoubleAllStuck
