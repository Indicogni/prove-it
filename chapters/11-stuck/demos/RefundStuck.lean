-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RefundStuck
Lesson 11-01's error: the refund promise, proved case by case. Which case does `omega` fail
in, and what do the constraints in its message say about the inputs?
-/
namespace RefundStuck

/-- Add a refund of `amount` credits to a wallet holding `balance`. The wallet may never hold
more than `cap` credits. -/
def refund (balance amount cap : Nat) : Nat :=
  if amount ≤ cap then balance + amount else cap

/-- A wallet that starts within the cap is still within it after a refund. -/
theorem refund_le_cap (balance amount cap : Nat) (h : balance ≤ cap) :
    refund balance amount cap ≤ cap := by
  by_cases hc : amount ≤ cap
  · rw [refund, ite_eq_left hc]
    omega
  · rw [refund, ite_eq_right hc]
    omega

end RefundStuck
