-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DvdCloseDeep
Lesson 43-03: the divisibility tactic `dvd_close` of `examples/DvdMacro.lean`, with its five
rules, and the sum rule's first step alone. What does `apply Nat.dvd_add` do to a goal with no
`+` in it, and what happens when `dvd_close` meets `3 ∣ y * 300`? Outputs pinned with
`#guard_msgs`.
-/
namespace DvdCloseDeep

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

-- The sum rule's first step on a product. Which goals are left?
/--
error: unsolved goals
case h₁
y : Nat
⊢ 3 ∣ y.mul 2

case h₂
y : Nat
⊢ 3 ∣ y
-/
#guard_msgs in
theorem sum_step_on_product (y : Nat) : 3 ∣ y * 3 := by
  apply Nat.dvd_add
  done

-- A true goal: 3 divides any multiple of 300. Does `dvd_close` close it?
/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
theorem big_factor (y : Nat) : 3 ∣ y * 300 := by dvd_close

end DvdCloseDeep
