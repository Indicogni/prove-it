-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RaisedLimit
Lesson 11-06 and AI item 11-ai1: the 2000th ticket, computed by unfolding the machine 2000
times. Lean stops at a limit; raising the limit lets the same steps finish. A third proof takes
a different route. Which proof would you keep, and why?
-/
namespace RaisedLimit

/-- The `n`-th ticket a machine prints: it starts at 0 and adds 2 each time. -/
def ticket : Nat → Nat
  | 0 => 0
  | n + 1 => ticket n + 2

/--
error: Tactic `simp` failed with a nested error:
maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : ticket 2000 = 4000 := by
  simp only [ticket]

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : ticket 2000 = 4000 := by
  decide

/-- The same unfolding, with the limit raised: it finishes. -/
theorem ticket_2000_raised : ticket 2000 = 4000 := by
  set_option maxRecDepth 100000 in
  simp only [ticket]

/-- A different route: the general fact, proved once for every `n`. -/
theorem ticket_eq (n : Nat) : ticket n = 2 * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    show ticket k + 2 = 2 * (k + 1)
    omega

/-- The 2000th ticket, from the general fact. -/
theorem ticket_2000 : ticket 2000 = 4000 := by
  rw [ticket_eq]

end RaisedLimit
