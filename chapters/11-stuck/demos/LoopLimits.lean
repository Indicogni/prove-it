-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LoopLimits
Lesson 11-06: two rewrite rules that undo each other, given to `simp`. Lean stops at a limit
and its message suggests raising that limit. What happens when you raise that limit to 5000?
-/
namespace LoopLimits

/-- Two times `n`. -/
def double (n : Nat) : Nat := 2 * n

/-- Two times `n`, under a second name. -/
def twice (n : Nat) : Nat := 2 * n

/-- `double` may be rewritten to `twice`. -/
theorem double_eq_twice (n : Nat) : double n = twice n := rfl

/-- `twice` may be rewritten to `double`. -/
theorem twice_eq_double (n : Nat) : twice n = double n := rfl

/--
warning: Possibly looping simp theorem: `double_eq_twice`

Note: Possibly caused by: `twice_eq_double`

Hint: You can disable a simp theorem from the default simp set by passing `- theoremName` to `simp`.
---
warning: Possibly looping simp theorem: `twice_eq_double`

Note: Possibly caused by: `double_eq_twice`

Hint: You can disable a simp theorem from the default simp set by passing `- theoremName` to `simp`.
---
error: Tactic `simp` failed with a nested error:
maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example (n : Nat) : double n = 2 * n := by
  simp only [double_eq_twice, twice_eq_double]

/--
warning: Possibly looping simp theorem: `double_eq_twice`

Note: Possibly caused by: `twice_eq_double`

Hint: You can disable a simp theorem from the default simp set by passing `- theoremName` to `simp`.
---
warning: Possibly looping simp theorem: `twice_eq_double`

Note: Possibly caused by: `double_eq_twice`

Hint: You can disable a simp theorem from the default simp set by passing `- theoremName` to `simp`.
---
error: Tactic `simp` failed with a nested error:
maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
set_option maxRecDepth 5000 in
example (n : Nat) : double n = 2 * n := by
  simp only [double_eq_twice, twice_eq_double]

/--
warning: Possibly looping simp theorem: `double_eq_twice`

Note: Possibly caused by: `twice_eq_double`

Hint: You can disable a simp theorem from the default simp set by passing `- theoremName` to `simp`.
---
warning: Possibly looping simp theorem: `twice_eq_double`

Note: Possibly caused by: `double_eq_twice`

Hint: You can disable a simp theorem from the default simp set by passing `- theoremName` to `simp`.
---
error: Tactic `simp` failed with a nested error:
maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
set_option maxHeartbeats 0 in
example (n : Nat) : double n = 2 * n := by
  simp only [double_eq_twice, twice_eq_double]

/-- The loop removed: one direction is enough. -/
theorem double_eq (n : Nat) : double n = 2 * n := by
  simp only [double_eq_twice]
  rfl

end LoopLimits
