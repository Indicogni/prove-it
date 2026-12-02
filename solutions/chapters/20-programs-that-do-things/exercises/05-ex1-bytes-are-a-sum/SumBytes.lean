-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumBytes
Warm-up 20-05-ex1. `sumArr` adds up the response sizes, in bytes, of a server's log with a `for`
loop. The first step is done: the loop is a left fold. Prove that the fold, started from any
total, adds the list's sum to it; then chain the two. Which accumulator does the step case need
its hypothesis for? Nothing here is about overflow: `Nat` has no largest value.
-/
namespace SumBytes

/-- The total of the response sizes in `a`, in bytes. -/
def sumArr (a : Array Nat) : Nat := Id.run do
  let mut s := 0
  for x in a do s := s + x
  return s

/-- Step 1 (done): the loop is a left fold of `+` over the array's list, from 0. -/
theorem sumArr_fold (a : Array Nat) : sumArr a = a.toList.foldl (· + ·) 0 := by
  simp [sumArr]

/-- Step 2: the fold, started from any total `acc`, ends at `acc` plus the list's sum. -/
theorem fold_add (xs : List Nat) (acc : Nat) : xs.foldl (· + ·) acc = acc + xs.sum := by
  -- >>> GAP g1 (warm-up): induction on the list, with the accumulator generalized.
  induction xs generalizing acc with
  | nil => simp
  | cons x xs ih =>
    rw [List.foldl_cons, ih, List.sum_cons]
    omega
  -- <<< GAP g1

/-- Step 3: the loop computes the sum of the sizes. -/
theorem sumArr_eq_sum (a : Array Nat) : sumArr a = a.toList.sum := by
  -- >>> GAP g2 (warm-up): rewrite with the two lemmas above, then close the arithmetic.
  rw [sumArr_fold, fold_add]
  omega
  -- <<< GAP g2

end SumBytes
