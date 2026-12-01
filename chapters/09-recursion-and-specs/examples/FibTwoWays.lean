-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FibTwoWays
The Fibonacci numbers twice: `fib`, read off the definition and slow, and `fibFast`, a loop that
carries two running values. A `#guard` compares them on some inputs; `fibFast_eq` compares them
on every input. How does the proof get from one call of the loop to the next? `fibCalls` counts
the calls the spec makes. No theorem here says how long either function takes to run.
-/
namespace FibTwoWays

/-- The Fibonacci numbers as the definition reads: each one is the sum of the two before it. -/
def fib : Nat → Nat
  | 0 => 0
  | 1 => 1
  | n + 2 => fib n + fib (n + 1)

/-- The loop: `a` and `b` are two neighbouring Fibonacci numbers, and each step moves one place
along. `k` counts the steps left. -/
def fibLoop : Nat → Nat → Nat → Nat
  | 0, a, _ => a
  | k + 1, a, b => fibLoop k b (a + b)

/-- The fast version: start the loop at the first two Fibonacci numbers and take `n` steps. -/
def fibFast (n : Nat) : Nat := fibLoop n 0 1

/-- How many calls of `fib` it takes to compute `fib n`, counting the first call. -/
def fibCalls : Nat → Nat
  | 0 => 1
  | 1 => 1
  | n + 2 => 1 + fibCalls n + fibCalls (n + 1)

#eval fibCalls 25 -- @at calls25

#eval fib 25 -- @at fib25

#eval fib 26 -- @at fib26

#eval fibFast 25 -- @at fast25

#eval fibFast 100 -- @at fast100

#guard (List.range 21).all (fun n => fibFast n == fib n)

/-- The loop invariant: started at two neighbouring Fibonacci numbers `fib n` and `fib (n + 1)`,
the loop lands `k` places further along. Why must the claim hold for every `n`, and not only
for the `n` you start with? -/
theorem fibLoop_eq (k n : Nat) : fibLoop k (fib n) (fib (n + 1)) = fib (n + k) := by
  induction k generalizing n -- @at s1
  next => rfl -- @at s2
  next k ih =>
    show fibLoop k (fib (n + 1)) (fib n + fib (n + 1)) = fib (n + (k + 1)) -- @at s3
    have h2 : fib n + fib (n + 1) = fib (n + 1 + 1) := rfl -- @at s4
    rw [h2, ih (n + 1)] -- @at s5
    have h3 : n + 1 + k = n + (k + 1) := by omega -- @at s6
    rw [h3] -- @at s7

/-- The bridge: the fast version and the definition agree on every input. -/
theorem fibFast_eq (n : Nat) : fibFast n = fib n := by
  have h := fibLoop_eq n 0 -- @at b1
  rw [Nat.zero_add n] at h -- @at b2
  exact h -- @at b3

/-- The cost of the spec: how does the number of calls compare with the number `fib` computes? -/
theorem fibCalls_eq (n : Nat) : fibCalls n + 1 = 2 * fib (n + 1) := by
  fun_induction fibCalls n with
  | case1 => rfl
  | case2 => rfl
  | case3 n ih1 ih2 =>
    show 1 + fibCalls n + fibCalls (n + 1) + 1 = 2 * fib (n + 2 + 1)
    have h : fib (n + 2 + 1) = fib (n + 1) + fib (n + 1 + 1) := rfl
    omega

end FibTwoWays
