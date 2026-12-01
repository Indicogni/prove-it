-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SlotLeftBehindAttempt
A teammate's attempt. A queue's buffer has 32 places, and a configuration check proved
`h : 32 = size`. The teammate rewrites the slot with the equation turned round, then hands over
the slot's own range proof. Lean refuses the last line. After which line does the goal stop
talking about the slot you can name?
-/
namespace SlotLeftBehindAttempt

/-- A position in a buffer with `size` places: an index together with a proof that it is in range. -/
structure Slot (size : Nat) where
  index : Nat
  inRange : index < size

theorem index_lt_32 (size : Nat) (h : 32 = size) (s : Slot size) : s.index < 32 := by
  rw [← h] at s -- @at t1
  exact s.inRange -- @at t2

end SlotLeftBehindAttempt
