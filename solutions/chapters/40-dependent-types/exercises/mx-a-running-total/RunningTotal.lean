-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RunningTotal
Mixed item for chapter 40. The sensor service sums a batch of readings on a small device, with a
loop that keeps a running total instead of building the sum from the end. Prove that the loop
computes the sum of the batch. The file says nothing about overflow: readings are `Nat`.
-/
namespace RunningTotal

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The sum of a batch of readings, from the end: the first reading plus the sum of the rest. -/
def Vec.sum : {n : Nat} → Vec Nat n → Nat
  | _, nil => 0
  | _, cons a xs => a + xs.sum

/-- The sum as the device computes it: a loop that adds each reading to the running total `acc`
and moves on, so nothing waits for the rest of the batch. -/
def Vec.sumAcc (acc : Nat) : {n : Nat} → Vec Nat n → Nat
  | _, nil => acc
  | _, cons a xs => xs.sumAcc (acc + a)

/-- info: 10 -/
#guard_msgs in
#eval (Vec.cons 1 (Vec.cons 2 (Vec.cons 3 (Vec.cons 4 Vec.nil)))).sumAcc 0

-- >>> GAP helpers (mixed): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- The loop, started from any running total, adds the sum of the batch to it. -/
theorem sumAcc_eq {n : Nat} (xs : Vec Nat n) (acc : Nat) : xs.sumAcc acc = acc + xs.sum := by
  -- >>> GAP g1 (mixed): for every batch and every starting total.
  induction xs generalizing acc with
  | nil => simp [Vec.sumAcc, Vec.sum]
  | cons a xs ih =>
    simp only [Vec.sumAcc, Vec.sum, ih]
    omega
  -- <<< GAP g1

/-- Started from 0, the loop computes the sum of the batch. -/
theorem sumAcc_zero {n : Nat} (xs : Vec Nat n) : xs.sumAcc 0 = xs.sum := by
  -- >>> GAP g2 (mixed): the device starts from 0.
  rw [sumAcc_eq]
  omega
  -- <<< GAP g2

end RunningTotal
