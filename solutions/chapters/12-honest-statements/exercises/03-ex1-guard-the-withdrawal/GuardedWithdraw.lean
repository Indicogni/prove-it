-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GuardedWithdraw
Warm-up for lesson 12-03. `withdraw` subtracts on `Nat`, so an overdraft truncates to 0, a junk
value. One more property of a withdrawal, "the balance went down by exactly the amount taken",
first with the guard `amt ≤ bal` and then without it. The file says nothing about an account that
refuses an overdraft; `tryWithdraw` (Core) does that.
-/
namespace GuardedWithdraw

/-- Take `amt` from `bal`. On `Nat`, taking more than the balance leaves 0. -/
def withdraw (bal amt : Nat) : Nat := bal - amt

/-- Worked: with the guard `amt ≤ bal`, no money appears or disappears. `unfold` puts the body of
`withdraw` in its place; `omega` then settles the arithmetic, using the guard. -/
theorem withdraw_conserves (bal amt : Nat) (h : amt ≤ bal) : withdraw bal amt + amt = bal := by
  unfold withdraw
  omega

-- >>> GAP g1 (warm-up): with the guard, the balance goes down by exactly `amt`; follow the worked proof.
theorem withdraw_taken (bal amt : Nat) (h : amt ≤ bal) : bal - withdraw bal amt = amt := by
  unfold withdraw
  omega
-- <<< GAP g1

-- >>> GAP g2 (warm-up): without the guard the same claim is false; one overdraft shows it.
theorem withdraw_taken_unguarded_fails : ¬ ∀ bal amt : Nat, bal - withdraw bal amt = amt := by
  intro h
  have h1 := h 20 100
  contradiction
-- <<< GAP g2

/-- Witness for `withdraw_taken`: the theorem applied at a balance of 20 and a withdrawal of 5,
where the guard `5 ≤ 20` holds. -/
theorem withdraw_taken_witness : 20 - withdraw 20 5 = 5 :=
  withdraw_taken 20 5 (by decide)

end GuardedWithdraw
