-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# RwCheapRfl
What `rw` runs after its rewrites: `rfl`, inside `with_reducible`, which lets `rfl` unfold only
definitions marked as reducible. `+` and `*` on `Nat` are not among them. Which goals does this
cheap `rfl` still close: arithmetic on numerals, a sum written two ways, a variable plus zero?
Read-only: `with_reducible` is not a course tactic; this file backs a deeper fold of lesson 07-02.
-/
namespace RwCheapRfl

/--
error: Tactic `rfl` failed: The left-hand side
  b + 0
is not definitionally equal to the right-hand side
  b

b : Nat
⊢ b + 0 = b
-/
#guard_msgs in
example (b : Nat) : b + 0 = b := by with_reducible rfl

example (b : Nat) : b + 0 = b := by rfl

example (b : Nat) : b = b := by with_reducible rfl

/--
error: Tactic `rfl` failed: The left-hand side
  b * 0
is not definitionally equal to the right-hand side
  0

b : Nat
⊢ b * 0 = 0
-/
#guard_msgs in
example (b : Nat) : b * 0 = 0 := by with_reducible rfl

/-! Arithmetic on numerals, and a numeral added to the same variable, close all the same. -/

example : (15 : Nat) + 1 = 16 := by with_reducible rfl

example (n : Nat) : n + 2 = n + 1 + 1 := by with_reducible rfl

/-! So a rewrite that leaves numerals behind closes its goal. -/

example (n : Nat) (h : n = 2) : n * 3 = 6 := by
  rw [h]

end RwCheapRfl
