-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ZeroAddRewrite
The chapter's second equation, `0 + n = n`, which `rfl` refused in lesson 07-01, proved by
rewriting with a library equation. Then: which `+` a rule changes, a rule used from right to
left, two ways to finish a goal that `rw` leaves open, and a rewrite with an "if and only if".
Everything here is about `Nat`; nothing is about code.
-/
namespace ZeroAddRewrite

/-- `0 + n = n`: computing cannot reach it, so use the library's proof of it. -/
theorem zero_add_rw (n : Nat) : 0 + n = n := by
  rw [Nat.zero_add] -- @at z1 -- @safe

/-- The goal has three sums. Which one does each rule change? -/
theorem first_match (a b c : Nat) : a + b + c = c + (b + a) := by
  rw [Nat.add_comm] -- @at f1 -- @safe
  rw [Nat.add_comm a b] -- @at f2 -- @safe

/-- The left side holds two copies of `a + b`. How many does one rewrite change? -/
theorem every_copy (a b : Nat) : (a + b) * (a + b) = (b + a) * (b + a) := by
  rw [Nat.add_comm] -- @at e1 -- @safe

/-- The same rule, read from right to left. -/
theorem regroup (a b c : Nat) : a + (b + c) = c + (a + b) := by
  rw [← Nat.add_assoc] -- @at g1 -- @safe
  rw [Nat.add_comm] -- @at g2 -- @safe

/-- After `rw [h]` the goal is `b + 0 = b`, which `rw` leaves open. Two ways to finish. -/
theorem then_rfl (a b : Nat) (h : a = b) : a + 0 = b := by
  rw [h] -- @at k1 -- @safe
  rfl -- @at k2 -- @safe

theorem one_more_rule (a b : Nat) (h : a = b) : a + 0 = b := by
  rw [h, Nat.add_zero] -- @at k3 -- @safe

/-- Rewriting with an "if and only if": `h` lets you trade `a ∣ c` for `b ∣ c` in the goal. -/
theorem dvd_of_iff (a b c : Nat) (h : a ∣ c ↔ b ∣ c) (hb : b ∣ c) : a ∣ c := by
  rw [h] -- @at i1 -- @safe
  exact hb -- @at i2 -- @safe

end ZeroAddRewrite
