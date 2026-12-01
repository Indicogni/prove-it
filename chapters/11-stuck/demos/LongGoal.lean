-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LongGoal
Lesson 11-06: three refunds applied to a wallet, and every definition unfolded at once. How
long is the goal now, and which part of it does the proof need?
-/
namespace LongGoal

/-- Add a refund of `amount` credits to a wallet holding `balance`, capped at `cap`. -/
def refundFixed (balance amount cap : Nat) : Nat :=
  if balance + amount ≤ cap then balance + amount else cap

/-- Apply a list of refunds in order, starting from `balance`. -/
def refundAll (cap : Nat) : Nat → List Nat → Nat
  | balance, [] => balance
  | balance, amount :: rest => refundAll cap (refundFixed balance amount cap) rest

theorem three_refunds (balance a b c : Nat) :
    refundAll 100 balance [a, b, c] ≤ 100 := by
  simp only [refundAll, refundFixed] -- @at s1
  sorry -- @at s2

end LongGoal
