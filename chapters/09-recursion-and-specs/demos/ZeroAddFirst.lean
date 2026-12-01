-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ZeroAddFirst
The last step of `fibFast_eq` (`examples/FibTwoWays.lean`), with the loop invariant at `0` as
the hypothesis `h`. It has two sums that start with `0`, `0 + 1` and `0 + n`, and only the second
one is in the way. `rw [Nat.zero_add]`
with no argument rewrites one of them. Which one, and what does Lean say at `exact h`?
-/
namespace ZeroAddFirst

def fib : Nat → Nat
  | 0 => 0
  | 1 => 1
  | n + 2 => fib n + fib (n + 1)

def fibLoop : Nat → Nat → Nat → Nat
  | 0, a, _ => a
  | k + 1, a, b => fibLoop k b (a + b)

def fibFast (n : Nat) : Nat := fibLoop n 0 1

/--
error: Type mismatch
  h
has type
  fibLoop n (fib 0) (fib 1) = fib (0 + n)
but is expected to have type
  fibFast n = fib n
-/
#guard_msgs in
example (n : Nat) (h : fibLoop n (fib 0) (fib (0 + 1)) = fib (0 + n)) :
    fibFast n = fib n := by
  rw [Nat.zero_add] at h
  exact h

/-- The same step with the argument `n` written out: which sums can the rewrite match now? -/
example (n : Nat) (h : fibLoop n (fib 0) (fib (0 + 1)) = fib (0 + n)) :
    fibFast n = fib n := by
  rw [Nat.zero_add n] at h
  exact h

end ZeroAddFirst
