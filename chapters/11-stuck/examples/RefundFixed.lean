-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RefundFixed
Lesson 11-01: the refund service with its guard corrected, and the promise proved case by
case. The guard now tests the new balance, not the refund alone. What does the theorem say
about wallets that start above the cap?
-/
namespace RefundFixed

/-- Add a refund of `amount` credits to a wallet holding `balance`, capped at `cap`: if the new
balance would pass the cap, the wallet is filled to the cap. -/
def refundFixed (balance amount cap : Nat) : Nat :=
  if balance + amount ≤ cap then balance + amount else cap

/-- A wallet that starts within the cap is still within it after a refund. -/
theorem refundFixed_le_cap (balance amount cap : Nat) (h : balance ≤ cap) :
    refundFixed balance amount cap ≤ cap := by
  by_cases hc : balance + amount ≤ cap -- @at s1
  · rw [refundFixed, ite_eq_left hc] -- @at s2
    omega -- @at s3
  · rw [refundFixed, ite_eq_right hc] -- @at s4
    omega -- @at s5

/-- The hypothesis can hold: a wallet of 80 credits under a cap of 100, refunded 50. -/
theorem refundFixed_le_cap_witness : refundFixed 80 50 100 ≤ 100 :=
  refundFixed_le_cap 80 50 100 (by decide)

end RefundFixed
