-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoCounters
Core exercise (math lens) for lesson 08-04. `prog_eq`, proved in full, is the lesson's
progression from any start. `climb` runs two counters for `n` rounds: each round the first goes up
by 1 and the second by 2, and at the end it reports their sum. Prove what it reports from any
starting pair, then from 0 and 0.
-/
namespace TwoCounters

/-- Term `n` of the progression that starts at `a` and goes up by 2. -/
def prog : Nat → Nat → Nat
  | a, 0 => a
  | a, n + 1 => prog (a + 2) n

/-- The lesson's proof: term `n` of the progression from any start `a` is `a + 2 * n`. -/
theorem prog_eq (a n : Nat) : prog a n = a + 2 * n := by
  induction n generalizing a with
  | zero =>
    rw [prog]
    omega
  | succ k ih =>
    rw [prog, ih]
    omega

/-- Two counters for `n` rounds: each round adds 1 to `a` and 2 to `b`; at the end, their sum. -/
def climb : Nat → Nat → Nat → Nat
  | 0, a, b => a + b
  | n + 1, a, b => climb n (a + 1) (b + 2)

/-- From any two starting values, `n` rounds add `3 * n` to their sum. -/
theorem climb_eq (n a b : Nat) : climb n a b = a + b + 3 * n := by
  -- >>> GAP g1 (core): the two counters from any starting pair.
  induction n generalizing a b with
  | zero =>
    rw [climb]
    omega
  | succ k ih =>
    rw [climb, ih]
    omega
  -- <<< GAP g1

/-- Started at 0 and 0, the counters add up to `3 * n` after `n` rounds. -/
theorem climb_zero (n : Nat) : climb n 0 0 = 3 * n := by
  -- >>> GAP g2 (core): the counters started at zero.
  rw [climb_eq]
  omega
  -- <<< GAP g2

end TwoCounters
