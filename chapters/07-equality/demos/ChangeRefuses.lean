-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ChangeRefuses
`change` replaces the goal with another statement, but only with one that Lean can compute to the
same thing. Asked to replace `n + 0 = n` with `n = n`, it agrees. Asked to replace `0 + n = n`
with `n = n`, what does it answer?
-/
namespace ChangeRefuses

example (n : Nat) : n + 0 = n := by
  change n = n
  rfl

/--
error: 'change' tactic failed, pattern
  n = n
is not definitionally equal to target
  0 + n = n
-/
#guard_msgs in
example (n : Nat) : 0 + n = n := by
  change n = n
  rfl

end ChangeRefuses
