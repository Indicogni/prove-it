-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ByInTermNoFallback
Lesson 43-03: two tactics, `dc` and `dc2`, each with two rules for goals such as `3 ∣ y * 3`.
The older rule of each is the same and works on that goal. The newer rule of `dc` checks a
divisibility with a `by` block inside a term; the newer rule of `dc2` makes the same check a
tactic step of its own. Does Lean fall back to the older rule in each case? And does the answer
for `dc` change when it runs inside `first`, `try` or after `<;>`? Outputs pinned with
`#guard_msgs`.
-/
namespace ByInTermNoFallback

syntax "dc" : tactic

macro_rules
  | `(tactic| dc) => `(tactic| (rw [Nat.mul_comm]; exact Nat.dvd_mul_right _ _))

macro_rules
  | `(tactic| dc) => `(tactic| exact Nat.dvd_trans (by decide) (Nat.dvd_mul_right _ _))

/--
error: Expected type must not contain free variables
  3 ∣ y

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
theorem by_in_term (y : Nat) : 3 ∣ y * 3 := by dc

theorem in_first (y : Nat) : 3 ∣ y * 3 := by first | dc | skip

/-- info: 'ByInTermNoFallback.in_first' does not depend on any axioms -/
#guard_msgs in
#print axioms in_first

theorem in_try (y : Nat) : 3 ∣ y * 3 := by try dc

/-- info: 'ByInTermNoFallback.in_try' does not depend on any axioms -/
#guard_msgs in
#print axioms in_try

theorem after_seq (y : Nat) : 3 ∣ y * 3 ∧ True := by constructor <;> first | dc | trivial

/-- info: 'ByInTermNoFallback.after_seq' does not depend on any axioms -/
#guard_msgs in
#print axioms after_seq

syntax "dc2" : tactic

macro_rules
  | `(tactic| dc2) => `(tactic| (rw [Nat.mul_comm]; exact Nat.dvd_mul_right _ _))

macro_rules
  | `(tactic| dc2) => `(tactic| (apply Nat.dvd_trans _ (Nat.dvd_mul_right _ _); decide))

theorem tactic_step (y : Nat) : 3 ∣ y * 3 := by dc2

end ByInTermNoFallback
