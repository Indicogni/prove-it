-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumAcc
Core 41-03-ex2, code lens: the refactor rule at work. `sumList` is the total of a list as the
specification states it; `sumFast` computes it with a running total, the way a loop would. Prove
the two equal as functions, then move any property at all from the specification to the fast
version. The file models totals of natural numbers only; it says nothing about overflow.
-/
namespace SumAcc

/-- The specification: the first value plus the total of the rest. -/
def sumList : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumList xs

/-- The loop of the fast version: carry a running total `acc`, add each value to it, and return
it when the list runs out. -/
def sumAcc (acc : Nat) : List Nat → Nat
  | [] => acc
  | x :: xs => sumAcc (acc + x) xs

/-- The fast version: the loop, started at 0. -/
def sumFast (xs : List Nat) : Nat := sumAcc 0 xs

/-- The loop, started at any running total, ends at that total plus the specification's total.
Why does the statement need `acc` to be arbitrary, and not 0? -/
theorem sumAcc_eq (acc : Nat) (xs : List Nat) : sumAcc acc xs = acc + sumList xs := by
  -- >>> GAP g1 (core): the loop, from any running total.
  induction xs generalizing acc with
  | nil =>
    simp [sumAcc, sumList]
  | cons x xs ih =>
    simp only [sumAcc, sumList]
    rw [ih]
    omega
  -- <<< GAP g1

/-- The fast version and the specification are the same function. -/
theorem fast_eq_spec : sumFast = sumList := by
  -- >>> GAP g2 (core): the fast version and the specification are one function.
  funext xs
  unfold sumFast
  rw [sumAcc_eq]
  omega
  -- <<< GAP g2

-- >>> GAP helpers (core): your lemmas, and the theorem `transport` the README names.
/-- Any property of the specification holds of the fast version. -/
theorem transport (P : (List Nat → Nat) → Prop) (h : P sumList) : P sumFast := by
  rw [fast_eq_spec]
  exact h
-- <<< GAP helpers

end SumAcc
