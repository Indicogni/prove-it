-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CalcEveryLink
A `calc` chain from `a + b + c` to `c + b + a`. Its first and last lines match the goal. Does
Lean check the links in between, and what happens when the chain stops one link short?
-/
namespace CalcEveryLink

/-! ## A middle link with the wrong reason -/

/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  ?n + ?m + ?k
in the target expression
  c + (a + b) = c + (b + a)

a b c : Nat
⊢ c + (a + b) = c + (b + a)
-/
#guard_msgs in
example (a b c : Nat) : a + b + c = c + b + a := by
  calc a + b + c = c + (a + b) := by rw [Nat.add_comm]
    _ = c + (b + a) := by rw [Nat.add_assoc]
    _ = c + b + a := by rw [Nat.add_assoc]

/-! ## The chain stops one link short of the goal -/

/--
error: unsolved goals
case calc.step
a b c : Nat
⊢ c + (b + a) = c + b + a
-/
#guard_msgs in
example (a b c : Nat) : a + b + c = c + b + a := by
  calc a + b + c = c + (a + b) := by rw [Nat.add_comm] -- @at k1 -- @choice
    _ = c + (b + a) := by rw [Nat.add_comm a b]

/-! ## Every link with its reason -/

theorem every_link (a b c : Nat) : a + b + c = c + b + a := by
  calc a + b + c = c + (a + b) := by rw [Nat.add_comm]
    _ = c + (b + a) := by rw [Nat.add_comm a b]
    _ = c + b + a := by rw [Nat.add_assoc]

end CalcEveryLink
