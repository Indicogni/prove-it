-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LoopStuck
Lesson 08-04's error. `sumLoop n acc` adds `n`, then `n - 1`, and so on down to 1, into the
accumulator `acc`. The claim says it ends at `sumTo n + acc`. The induction keeps `acc` fixed.
In the step case, which accumulator does the hypothesis talk about, and which one does the goal
need?
-/
namespace LoopStuck

/-- The sum `0 + 1 + 2 + … + n`, built one number per call. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- The same sum as a loop: add `n`, then `n - 1`, … into the accumulator `acc`. -/
def sumLoop : Nat → Nat → Nat
  | 0, acc => acc
  | n + 1, acc => sumLoop n (acc + (n + 1))

theorem sumLoop_eq (n acc : Nat) : sumLoop n acc = sumTo n + acc := by
  induction n with
  | zero =>
    rw [sumLoop, sumTo]
    omega
  | succ k ih =>
    rw [sumLoop, sumTo] -- @at stuck
    omega

end LoopStuck
