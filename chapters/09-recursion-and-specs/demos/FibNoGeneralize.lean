-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FibNoGeneralize
The loop invariant of `examples/FibTwoWays.lean`, with `generalizing n` deleted from the
`induction` line. The step still asks for the hypothesis at the next start, `n + 1`. What does
Lean say at `ih (n + 1)`?
-/
namespace FibNoGeneralize

def fib : Nat → Nat
  | 0 => 0
  | 1 => 1
  | n + 2 => fib n + fib (n + 1)

def fibLoop : Nat → Nat → Nat → Nat
  | 0, a, _ => a
  | k + 1, a, b => fibLoop k b (a + b)

theorem fibLoop_eq (k n : Nat) : fibLoop k (fib n) (fib (n + 1)) = fib (n + k) := by
  induction k
  next => rfl
  next k ih =>
    show fibLoop k (fib (n + 1)) (fib n + fib (n + 1)) = fib (n + (k + 1))
    have h2 : fib n + fib (n + 1) = fib (n + 1 + 1) := rfl
    rw [h2, ih (n + 1)]
    have h3 : n + 1 + k = n + (k + 1) := by omega
    rw [h3]

end FibNoGeneralize
