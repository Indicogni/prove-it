-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TicketStuck
Lesson 11-01: the ticket machine's induction step, handed to `omega`. What does `omega`'s message
say, and does its advice help here?
-/
namespace TicketStuck

/-- The `n`-th ticket a machine prints: it starts at 0 and adds 2 each time. -/
def ticket : Nat → Nat
  | 0 => 0
  | n + 1 => ticket n + 2

/-- The machine never prints ticket 7. -/
theorem ticket_ne_seven (n : Nat) : ticket n ≠ 7 := by
  induction n with
  | zero => decide
  | succ k ih =>
    show ticket k + 2 ≠ 7
    omega

end TicketStuck
