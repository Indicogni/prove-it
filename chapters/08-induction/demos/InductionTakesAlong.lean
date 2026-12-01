-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InductionTakesAlong
What `induction n` does with the other hypotheses. `hn` mentions `n`; `ha` mentions only `acc`.
After the induction line, read both cases: where did `hn` go, and where did `ha` go?
-/
namespace InductionTakesAlong

/-- The sum `0 + 1 + 2 + … + n`, built one number per call. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- The same sum as a loop: add `n`, then `n - 1`, … into the accumulator `acc`. -/
def sumLoop : Nat → Nat → Nat
  | 0, acc => acc
  | n + 1, acc => sumLoop n (acc + (n + 1))

theorem sumLoop_small (n acc : Nat) (hn : n ≤ 10) (ha : acc ≤ 5) :
    sumLoop n acc = sumTo n + acc := by
  induction n with -- @at t1 -- @safe
  | zero =>
    rw [sumLoop, sumTo] -- @at t2 -- @safe
    omega -- @at t3 -- @safe
  | succ k ih =>
    sorry -- @at t4

end InductionTakesAlong
