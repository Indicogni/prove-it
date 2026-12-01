-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PaysAndConserves
A teammate's proof about the guarded withdrawal: when the balance covers the amount, it pays the
new balance, and the new balance plus the amount is the old one. An assistant summarised the
proof state after `constructor` in one line. Read the real state there: how many goals are open,
and what does each one ask?
-/
namespace PaysAndConserves

/-- Take `amt` from `bal` if there is enough; otherwise refuse with `none`. -/
def tryWithdraw (bal amt : Nat) : Option Nat :=
  if amt ≤ bal then some (bal - amt) else none

theorem tryWithdraw_pays (bal amt : Nat) (h : amt ≤ bal) :
    tryWithdraw bal amt = some (bal - amt) ∧ bal - amt + amt = bal := by
  constructor -- @at s1
  · unfold tryWithdraw -- @at s2
    simp [h] -- @at s3
  · omega -- @at s4

end PaysAndConserves
