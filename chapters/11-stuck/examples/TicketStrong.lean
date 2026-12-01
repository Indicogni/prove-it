-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TicketStrong
Lesson 11-01: the ticket machine again. The claim "never 7" is proved by first proving more:
exactly which ticket the machine prints at each step. Why does the stronger statement go
through by induction when the weaker one stopped?
-/
namespace TicketStrong

/-- The `n`-th ticket a machine prints: it starts at 0 and adds 2 each time. -/
def ticket : Nat → Nat
  | 0 => 0
  | n + 1 => ticket n + 2

/-- The stronger statement: the `n`-th ticket is `2 * n`. -/
theorem ticket_eq (n : Nat) : ticket n = 2 * n := by
  induction n with -- @at s1
  | zero => rfl -- @at s2
  | succ k ih =>
    show ticket k + 2 = 2 * (k + 1) -- @at s3
    omega -- @at s4

/-- The original claim follows from the stronger one. -/
theorem ticket_ne_seven (n : Nat) : ticket n ≠ 7 := by
  have h := ticket_eq n -- @at s5
  omega -- @at s6

end TicketStrong
