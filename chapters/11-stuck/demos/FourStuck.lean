-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FourStuck
Lesson 11-01: four proof attempts that stop, each at an `omega` that cannot close its goal. A
refund service, a ring buffer, a ticket machine and a fact about consecutive numbers. For each,
read the state at the step that fails: is the claim false, or is the proof missing something?
And if the claim is false, is it the code or the statement that is wrong?
-/
namespace FourStuck

/-- Add a refund of `amount` credits to a wallet holding `balance`. The wallet may never hold
more than `cap` credits. -/
def refund (balance amount cap : Nat) : Nat :=
  if amount ≤ cap then balance + amount else cap

/-- A wallet that starts within the cap is still within it after a refund. -/
theorem refund_le_cap (balance amount cap : Nat) (h : balance ≤ cap) :
    refund balance amount cap ≤ cap := by
  by_cases hc : amount ≤ cap -- @at a1
  · rw [refund, ite_eq_left hc] -- @at a2
    omega -- @at a3
  · rw [refund, ite_eq_right hc] -- @at a4
    omega -- @at a5

/-- The slot after `cursor` in a ring buffer with `capacity` slots: one step on, wrapping round. -/
def nextSlot (cursor capacity : Nat) : Nat :=
  (cursor + 1) % capacity

/-- The next slot is always a valid slot number. -/
theorem nextSlot_lt (cursor capacity : Nat) : nextSlot cursor capacity < capacity := by
  unfold nextSlot -- @at b1
  omega -- @at b2

/-- The `n`-th ticket a machine prints: it starts at 0 and adds 2 each time. -/
def ticket : Nat → Nat
  | 0 => 0
  | n + 1 => ticket n + 2

/-- The machine never prints ticket 7. -/
theorem ticket_ne_seven (n : Nat) : ticket n ≠ 7 := by
  induction n with -- @at c1
  | zero => decide -- @at c2
  | succ k ih =>
    show ticket k + 2 ≠ 7 -- @at c3
    omega -- @at c4

/-- The product of two consecutive numbers is even. -/
theorem even_product (n : Nat) : 2 ∣ n * (n + 1) := by
  omega -- @at d1

end FourStuck
