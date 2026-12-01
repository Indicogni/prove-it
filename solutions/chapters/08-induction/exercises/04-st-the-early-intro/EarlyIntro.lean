-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EarlyIntro
Read-the-state item for lesson 08-04. `demos/EarlyIntroAttempt.lean` tries this statement by
taking the accumulator first and inducting second, and gets stuck in the step case. Here you prove
the same statement. It says nothing about how fast the loop runs.
-/
namespace EarlyIntro

/-- The sum `0 + 1 + 2 + … + n`, built one number per call. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- The same sum as a loop: add `n`, then `n - 1`, … into the accumulator `acc`. -/
def sumLoop : Nat → Nat → Nat
  | 0, acc => acc
  | n + 1, acc => sumLoop n (acc + (n + 1))

/-- For every accumulator, the loop ends at the sum plus the accumulator. The `∀ acc` is part of
the statement, after the colon. -/
theorem sumLoop_eq_all (n : Nat) : ∀ acc : Nat, sumLoop n acc = sumTo n + acc := by
  -- >>> GAP g1 (read-state): prove the statement for every accumulator.
  induction n with
  | zero =>
    intro acc
    rw [sumLoop, sumTo]
    omega
  | succ k ih =>
    intro acc
    rw [sumLoop, ih, sumTo]
    omega
  -- <<< GAP g1

end EarlyIntro
