-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BackoffGuard
Warm-up for lesson 11-01. A client retries a failed request after a wait, and doubles the wait
before each new try, up to a ceiling `maxDelay`. A teammate wrote the step as
`if delay ≤ maxDelay then 2 * delay else maxDelay`, and the promise `nextDelay_le` will not
prove for it. Is the code wrong, or the promise? Write the step so that both promises hold.
-/
namespace BackoffGuard

/-- The wait before the next try, in milliseconds, from the wait before this one. A teammate's
version: `if delay ≤ maxDelay then 2 * delay else maxDelay`. -/
-- >>> GAP s1 (warm-up): twice the delay, or maxDelay when twice the delay would pass it.
def nextDelay (delay maxDelay : Nat) : Nat :=
  if 2 * delay ≤ maxDelay then 2 * delay else maxDelay
-- <<< GAP s1

/-- The wait never passes the ceiling. -/
-- >>> GAP g1 (warm-up): split on the condition of the `if`, then close each case.
theorem nextDelay_le (delay maxDelay : Nat) : nextDelay delay maxDelay ≤ maxDelay := by
  by_cases hc : 2 * delay ≤ maxDelay
  · rw [nextDelay, ite_eq_left hc]
    omega
  · rw [nextDelay, ite_eq_right hc]
    omega
-- <<< GAP g1

/-- While twice the delay fits under the ceiling, the wait doubles. -/
-- >>> GAP g2 (warm-up): the hypothesis decides the `if`.
theorem nextDelay_doubles (delay maxDelay : Nat) (h : 2 * delay ≤ maxDelay) :
    nextDelay delay maxDelay = 2 * delay := by
  rw [nextDelay, ite_eq_left h]
-- <<< GAP g2

/-- When twice the delay would pass the ceiling, the wait is the ceiling itself. -/
-- >>> GAP g3 (warm-up): the hypothesis decides the `if` the other way.
theorem nextDelay_capped (delay maxDelay : Nat) (h : maxDelay < 2 * delay) :
    nextDelay delay maxDelay = maxDelay := by
  rw [nextDelay, ite_eq_right (by omega)]
-- <<< GAP g3

/-- The hypothesis of `nextDelay_doubles` can hold: a wait of 3 under a ceiling of 10. -/
theorem nextDelay_doubles_witness : nextDelay 3 10 = 6 :=
  nextDelay_doubles 3 10 (by decide)

/-- The hypothesis of `nextDelay_capped` can hold: a wait of 6 under a ceiling of 10. -/
theorem nextDelay_capped_witness : nextDelay 6 10 = 10 :=
  nextDelay_capped 6 10 (by decide)

end BackoffGuard
