-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# DecideRevert
Lesson 10-02. `decide` refuses `n % 2 = 0 ∨ n % 2 = 1` because of the free variable `n`, and its
hint names the option `+revert`, which this course does not use. What does that option do to
the goal, and does `decide` then succeed?
-/
namespace DecideRevert

/--
error: failed to synthesize
  Decidable (∀ (n : Nat), n % 2 = 0 ∨ n % 2 = 1)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
example (n : Nat) : n % 2 = 0 ∨ n % 2 = 1 := by
  decide +revert

end DecideRevert
