-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RefundAllPlan
Lesson 11-04: a day of refunds applied one after another, and the promise that the wallet ends
within the cap. The induction is written in full; the one step it needs about a single refund is
a `have` whose proof is still `sorry`. Does the rest of the proof check?
-/
namespace RefundAllPlan

/-- Add a refund of `amount` credits to a wallet holding `balance`, capped at `cap`. -/
def refundFixed (balance amount cap : Nat) : Nat :=
  if balance + amount ≤ cap then balance + amount else cap

/-- Apply a list of refunds in order, starting from `balance`. -/
def refundAll (cap : Nat) : Nat → List Nat → Nat
  | balance, [] => balance
  | balance, amount :: rest => refundAll cap (refundFixed balance amount cap) rest

/-- A wallet that starts within the cap ends within it, whatever the refunds. -/
theorem refundAll_le_cap (cap balance : Nat) (amounts : List Nat) (h : balance ≤ cap) :
    refundAll cap balance amounts ≤ cap := by
  induction amounts generalizing balance with -- @at s1
  | nil => exact h -- @at s2
  | cons amount rest ih =>
    have step : refundFixed balance amount cap ≤ cap := by -- @at s3
      sorry
    exact ih (refundFixed balance amount cap) step -- @at s4

end RefundAllPlan
