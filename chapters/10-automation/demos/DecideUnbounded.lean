-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideUnbounded
Lesson 10-02. `∀ n : Nat, n + 0 = n` has no free variable: the `n` is bound by the `∀`. Is that
enough for `decide`? And what changes when the `∀` ranges over the numbers below 3?
-/
namespace DecideUnbounded

/--
error: failed to synthesize
  Decidable (∀ (n : Nat), n + 0 = n)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
example : ∀ n : Nat, n + 0 = n := by
  decide

/-- The same claim for every `n` below 3: a finite list of checks. -/
theorem below_three : ∀ n, n < 3 → n + 0 = n := by
  decide

end DecideUnbounded
