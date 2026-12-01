-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DaggerUnknown
Lesson 11-06's error: the induction of `DaggerNames`, where a later line uses the name `ih`
without ever giving it. What does Lean report?
-/
namespace DaggerUnknown

/-- The `n`-th ticket a machine prints: it starts at 0 and adds 2 each time. -/
def ticket : Nat → Nat
  | 0 => 0
  | n + 1 => ticket n + 2

theorem ticket_even (n : Nat) : ticket n % 2 = 0 := by
  induction n
  · rfl
  · show (ticket _ + 2) % 2 = 0
    have h := ih
    omega

end DaggerUnknown
