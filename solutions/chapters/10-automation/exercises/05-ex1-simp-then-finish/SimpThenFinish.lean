-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpThenFinish
Warm-up for lesson 10-05. Two claims about a retry schedule. In the first, the hypothesis and
the goal say the same thing about a log's length in different words. In the second, `simp only`
gets part of the way and a decider must finish. Predict what `simp only` leaves before you run it.
-/
namespace SimpThenFinish

/-- The total wait of a retry schedule: the sum of its delays, in milliseconds. -/
def totalWait : List Nat → Nat
  | [] => 0
  | d :: ds => d + totalWait ds

/-- `h` counts the log with nothing appended. The goal counts the log itself. -/
-- >>> GAP g1 (warm-up): simplify h and the goal, then close the goal with h, in one line.
theorem length_append_nil_eq (xs : List Nat) (n : Nat) (h : (xs ++ []).length = n) :
    xs.length = n := by
  simpa using h
-- <<< GAP g1

/-- A schedule with two more delays in front, `a` and then `b`. If the old total plus `a` stays
below `n`, the new total is at most `n + b`. -/
-- >>> GAP g2 (warm-up): rewrite with simp only, naming the definition, then finish what it leaves.
theorem wait_two_more_le (ds : List Nat) (a b n : Nat) (h : totalWait ds + a < n) :
    totalWait (a :: b :: ds) ≤ n + b := by
  simp only [totalWait]
  omega
-- <<< GAP g2

/-- Witness for `length_append_nil_eq`: the log `[7]` and `n := 1`. -/
theorem length_append_nil_eq_witness : [7].length = 1 :=
  length_append_nil_eq [7] 1 (by decide)

/-- Witness for `wait_two_more_le`: the schedule `[7]`, two delays `3` and `5` in front, and
`n := 11`. -/
theorem wait_two_more_le_witness : totalWait (3 :: 5 :: [7]) ≤ 11 + 5 :=
  wait_two_more_le [7] 3 5 11 (by decide)

end SimpThenFinish
