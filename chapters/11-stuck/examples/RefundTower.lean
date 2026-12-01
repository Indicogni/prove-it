-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RefundTower
Lesson 11-06: three refunds in a row, the claim of `demos/LongGoal`. This time the proof never
unfolds the `if`s. It restates the goal as three nested refunds and uses a lemma about one
refund. How many times does the proof need that lemma, and why?
-/
namespace RefundTower

/-- Add a refund of `amount` credits to a wallet holding `balance`, capped at `cap`. -/
def refundFixed (balance amount cap : Nat) : Nat :=
  if balance + amount ≤ cap then balance + amount else cap

/-- Apply a list of refunds in order, starting from `balance`. -/
def refundAll (cap : Nat) : Nat → List Nat → Nat
  | balance, [] => balance
  | balance, amount :: rest => refundAll cap (refundFixed balance amount cap) rest

/-- One refund never takes a wallet over the cap (lesson 11-04). -/
theorem refundFixed_le_cap (balance amount cap : Nat) :
    refundFixed balance amount cap ≤ cap := by
  by_cases hc : balance + amount ≤ cap
  · rw [refundFixed, ite_eq_left hc]
    omega
  · rw [refundFixed, ite_eq_right hc]
    omega

/-- Three refunds in a row, under a cap of 100. -/
theorem three_refunds (balance a b c : Nat) :
    refundAll 100 balance [a, b, c] ≤ 100 := by
  show refundFixed (refundFixed (refundFixed balance a 100) b 100) c 100 ≤ 100 -- @at s1
  exact refundFixed_le_cap (refundFixed (refundFixed balance a 100) b 100) c 100 -- @at s2

end RefundTower
