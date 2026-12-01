-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LoopStuckNoIh
The stuck step of `demos/LoopStuck.lean`, with one change: `clear ih` removes the induction
hypothesis before `omega` runs. Compare the two messages line by line: which constraint came
from `ih`?
-/
namespace LoopStuckNoIh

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
    rw [sumLoop, sumTo]
    clear ih
    omega

end LoopStuckNoIh
