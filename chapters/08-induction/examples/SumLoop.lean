-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumLoop
The Gauss sum two ways: `sumTo` adds the numbers from the top down, and `sumLoop` does it as a
loop that carries a running total, the accumulator `acc`. The proof says the loop computes the sum
for every start value of the accumulator, then takes the start value 0. Every step carries its
SAFE or CHOICE label for Proof Theater (lesson 08-04). It says nothing about how fast either
function runs.
-/
namespace SumLoop

/-- The sum `0 + 1 + 2 + … + n`, built one number per call. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- The same sum as a loop: add `n`, then `n - 1`, … into the accumulator `acc`. -/
def sumLoop : Nat → Nat → Nat
  | 0, acc => acc
  | n + 1, acc => sumLoop n (acc + (n + 1))

/-- The loop ends at the sum plus whatever the accumulator held at the start. In the step case,
which accumulator does the hypothesis talk about? -/
theorem sumLoop_eq (n acc : Nat) : sumLoop n acc = sumTo n + acc := by
  induction n generalizing acc with -- @at s1 -- @safe
  | zero =>
    rw [sumLoop, sumTo] -- @at s2 -- @safe
    omega -- @at s3 -- @safe
  | succ k ih =>
    rw [sumLoop] -- @at s4 -- @safe
    rw [ih] -- @at s5 -- @safe
    rw [sumTo] -- @at s6 -- @safe
    omega -- @at s7 -- @safe

/-- Started at 0, the loop computes the sum: the special case, taken from the general one. -/
theorem sumLoop_zero (n : Nat) : sumLoop n 0 = sumTo n := by
  rw [sumLoop_eq] -- @at c1 -- @safe
  omega -- @at c2 -- @safe

end SumLoop
