-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WithdrawJunk
A withdrawal on `Nat` balances. The caller pays out `amt` and stores `withdraw bal amt` as the new
balance. Two properties build: the balance never grows, and an overdraft leaves 0. Withdraw 100
from a balance of 20: what is left, how much money is there now, and what would the same
subtraction give on the integers?
-/
namespace WithdrawJunk

/-- Take `amt` from `bal`. -/
def withdraw (bal amt : Nat) : Nat := bal - amt

#eval withdraw 20 100 -- @at leftOver

#eval withdraw 20 100 + 100 -- @at moneyAfter

#eval (20 : Int) - 100 -- @at intOverdraft

theorem withdraw_never_grows (bal amt : Nat) : withdraw bal amt ≤ bal := by
  unfold withdraw
  omega

theorem withdraw_overdraft_empties (bal amt : Nat) (h : bal < amt) : withdraw bal amt = 0 := by
  unfold withdraw
  omega

theorem zero_le_any (n : Nat) : 0 ≤ n := by
  omega

theorem withdraw_not_conserving : ¬ ∀ bal amt : Nat, withdraw bal amt + amt = bal := by
  intro h
  have h1 := h 20 100
  contradiction

theorem withdraw_conserves (bal amt : Nat) (h : amt ≤ bal) : withdraw bal amt + amt = bal := by
  unfold withdraw
  omega

end WithdrawJunk
