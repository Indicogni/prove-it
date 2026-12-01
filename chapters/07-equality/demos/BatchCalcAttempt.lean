-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BatchCalcAttempt
Read-the-state item 07-05-st. A teammate counts the items in `n + 1` batches of `k` items and
writes the count as `k + k * n`, with a `calc` chain of four links. Lean refuses the chain. The
message it prints, captured by `#guard_msgs`, is the comment directly above the attempt. Which
link does it come from, and what would Lean have had to look for there?
-/
namespace BatchCalcAttempt

/--
error: Invalid rewrite argument: The pattern to be substituted is a metavariable (`?n`) in this equality
  ?n = 1 * ?n
-/
#guard_msgs in
example (n k : Nat) : (n + 1) * k = k + k * n := by
  calc (n + 1) * k
      = n * k + 1 * k := by
        rw [Nat.add_mul]
    _ = n * k + k := by
        rw [← Nat.one_mul]
    _ = k + n * k := by
        rw [Nat.add_comm]
    _ = k + k * n := by
        rw [Nat.mul_comm n k]

end BatchCalcAttempt
