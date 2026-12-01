-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EarlyIntroAttempt
A teammate's attempt, for the read-the-state item of lesson 08-04. The statement says the loop
`sumLoop` ends at `sumTo n + acc` for every accumulator `acc`. The teammate takes `acc` first,
then inducts on `n`, and stops at the `sorry` in the step case. Read the state after each line:
which line decided what the hypothesis `ih` talks about?
-/
namespace EarlyIntroAttempt

/-- The sum `0 + 1 + 2 + … + n`, built one number per call. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- The same sum as a loop: add `n`, then `n - 1`, … into the accumulator `acc`. -/
def sumLoop : Nat → Nat → Nat
  | 0, acc => acc
  | n + 1, acc => sumLoop n (acc + (n + 1))

theorem sumLoop_eq_all (n : Nat) : ∀ acc : Nat, sumLoop n acc = sumTo n + acc := by
  intro acc -- @at e1 -- @safe
  induction n with -- @at e2 -- @safe
  | zero =>
    rw [sumLoop, sumTo] -- @at e3 -- @safe
    omega -- @at e4 -- @safe
  | succ k ih =>
    rw [sumLoop, sumTo] -- @at e5 -- @safe
    sorry

end EarlyIntroAttempt
