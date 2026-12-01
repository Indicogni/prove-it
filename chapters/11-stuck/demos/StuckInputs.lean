-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StuckInputs
Lessons 11-01 and 11-02: run the functions of `FourStuck`, and the corrected refund, on a few
inputs. Which inputs keep every hypothesis of the stuck theorem, and what does each function
return on them?
-/
namespace StuckInputs

/-- The refund service of `FourStuck`, copied: the wallet may never hold more than `cap`. -/
def refund (balance amount cap : Nat) : Nat :=
  if amount ≤ cap then balance + amount else cap

/-- The corrected refund of `examples/RefundFixed`, copied: the guard tests the new balance. -/
def refundFixed (balance amount cap : Nat) : Nat :=
  if balance + amount ≤ cap then balance + amount else cap

/-- The ring buffer step of `FourStuck`, copied. -/
def nextSlot (cursor capacity : Nat) : Nat :=
  (cursor + 1) % capacity

/-- The ticket machine of `FourStuck`, copied. -/
def ticket : Nat → Nat
  | 0 => 0
  | n + 1 => ticket n + 2

/-- info: 130 -/
#guard_msgs in
#eval refund 80 50 100

/-- info: 2 -/
#guard_msgs in
#eval refund 1 1 1

/-- info: 100 -/
#guard_msgs in
#eval refund 80 150 100

/-- info: 100 -/
#guard_msgs in
#eval refundFixed 80 50 100

/-- info: 100 -/
#guard_msgs in
#eval refundFixed 150 10 100

/-- info: 1 -/
#guard_msgs in
#eval nextSlot 0 0

/-- info: 0 -/
#guard_msgs in
#eval nextSlot 4 5

/-- info: 7 -/
#guard_msgs in
#eval nextSlot 6 0

/-- info: [0, 2, 4, 6, 8, 10] -/
#guard_msgs in
#eval [ticket 0, ticket 1, ticket 2, ticket 3, ticket 4, ticket 5]

#eval refund 80 50 100 -- @at refundBig
#eval refund 1 1 1 -- @at refundSmall
#eval refund 80 150 100 -- @at refundCapped
#eval refundFixed 80 50 100 -- @at refundFilled
#eval refundFixed 150 10 100 -- @at refundDown
#eval nextSlot 0 0 -- @at slotEmpty
#eval nextSlot 4 5 -- @at slotWrap
#eval nextSlot 6 0 -- @at slotSixEmpty
#eval ticket 3 -- @at ticketThree

end StuckInputs
