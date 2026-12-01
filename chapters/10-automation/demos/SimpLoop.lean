-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpLoop
Lesson 10-01's loop. `double n` is `n + n`. A teammate tags `double_eq` with `@[simp]` so that
`simp` turns `double n` into `2 * n`, then tags the reverse equation too, "so that `simp` can
also go back". Each lemma is true. Together they undo each other, and `simp` rewrites until
Lean's recursion limit stops it. `#guard_msgs` pins the message Lean prints.
-/
namespace SimpLoop

/-- Twice `n`, written as an addition. -/
def double (n : Nat) : Nat := n + n

@[simp] theorem double_eq (n : Nat) : double n = 2 * n := by
  unfold double
  omega

@[simp] theorem two_mul_eq (n : Nat) : 2 * n = double n := by
  unfold double
  omega

/--
error: Tactic `simp` failed with a nested error:
maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example (a b : Nat) : double (a + b) = double a + double b := by
  simp

end SimpLoop
