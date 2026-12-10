-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DvdCloseFails
Lesson 43-03: the divisibility tactic `dvd_close` of `examples/DvdMacro.lean`, used on a sum with
one summand it cannot close. Which rule's error does Lean show, and about which goal? And what
does `decide +revert`, the option the hint suggests, do with the same goal? Outputs pinned with
`#guard_msgs`.
-/
namespace DvdCloseFails

/-- A tactic for goals of the form `d ∣ e`; the rules below give it its meaning. -/
syntax "dvd_close" : tactic

macro_rules
  | `(tactic| dvd_close) => `(tactic| decide)
macro_rules
  | `(tactic| dvd_close) => `(tactic| exact Nat.dvd_refl _)
macro_rules
  | `(tactic| dvd_close) => `(tactic| exact Nat.dvd_mul_right _ _)
macro_rules
  | `(tactic| dvd_close) => `(tactic| (rw [Nat.mul_comm]; exact Nat.dvd_mul_right _ _))
macro_rules
  | `(tactic| dvd_close) => `(tactic| (apply Nat.dvd_add <;> dvd_close))

/--
error: Expected type must not contain free variables
  3 ∣ 3 * x + y

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
theorem not_every_sum (x y : Nat) : 3 ∣ 3 * x + y := by
  dvd_close

/--
error: failed to synthesize
  Decidable (∀ (x y : Nat), 3 ∣ 3 * x + y)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
theorem with_revert (x y : Nat) : 3 ∣ 3 * x + y := by
  decide +revert

end DvdCloseFails
