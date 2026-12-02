-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InjectionNeedsConstructors
Lesson 24-03: `half 7 = half 6` holds (lesson 24-01), so `half` sends two inputs to one output.
Can `injection` turn `half a = half b` into `a = b`? What does Lean answer?
-/
namespace InjectionNeedsConstructors

/-- Halving with `Nat` division, the "decoder" of lesson 24-01. -/
def half (m : Nat) : Nat := m / 2

/--
error: Tactic `injection` failed: equality of constructor applications expected

a b : Nat
h : half a = half b
⊢ a = b
-/
#guard_msgs in
example (a b : Nat) (h : half a = half b) : a = b := by
  injection h

end InjectionNeedsConstructors
