-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RefundAll
Lesson 11-04: the plan of `RefundAllPlan`, finished. The step about one refund became a lemma
of its own, proved once and used in every step of the induction. What does the lemma
assume about the balance before the refund?
-/
namespace RefundAll

/-- Add a refund of `amount` credits to a wallet holding `balance`, capped at `cap`. -/
def refundFixed (balance amount cap : Nat) : Nat :=
  if balance + amount ≤ cap then balance + amount else cap

/-- Apply a list of refunds in order, starting from `balance`. -/
def refundAll (cap : Nat) : Nat → List Nat → Nat
  | balance, [] => balance
  | balance, amount :: rest => refundAll cap (refundFixed balance amount cap) rest

/-- One refund never takes a wallet over the cap. It needs no hypothesis about the balance
before the refund: Lean's linter said so in lesson 11-01. -/
theorem refundFixed_le_cap (balance amount cap : Nat) :
    refundFixed balance amount cap ≤ cap := by
  by_cases hc : balance + amount ≤ cap -- @at r1
  · rw [refundFixed, ite_eq_left hc] -- @at r2
    omega -- @at r3
  · rw [refundFixed, ite_eq_right hc] -- @at r4
    omega -- @at r5

/-- A wallet that starts within the cap ends within it, whatever the refunds. -/
theorem refundAll_le_cap (cap balance : Nat) (amounts : List Nat) (h : balance ≤ cap) :
    refundAll cap balance amounts ≤ cap := by
  induction amounts generalizing balance with -- @at s1
  | nil => exact h -- @at s2
  | cons amount rest ih =>
    exact ih (refundFixed balance amount cap) (refundFixed_le_cap balance amount cap) -- @at s3

/-- The hypothesis can hold: three refunds into a wallet of 80 under a cap of 100. -/
theorem refundAll_le_cap_witness : refundAll 100 80 [10, 20, 30] ≤ 100 :=
  refundAll_le_cap 100 80 [10, 20, 30] (by decide)

end RefundAll
