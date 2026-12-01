-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Withdrawals
Core (code) for lesson 11-04. A wallet pays a day of purchases, one after another, refusing any
it cannot afford. The promise: the wallet never ends the day with more than it started with.
The induction needs one fact about a single payment. State that fact as a lemma of its own,
with only the hypotheses it needs, prove it, and use it in the step.
-/
namespace Withdrawals

/-- Pay `cost` from a wallet holding `balance`: paid when the wallet holds enough, refused
(balance unchanged) when it does not. This is the payment of lesson 11-01, as fixed there. -/
def spend (balance cost : Nat) : Nat :=
  if cost ≤ balance then balance - cost else balance

/-- Pay a list of purchases in order, starting from `balance`. -/
def spendAll : Nat → List Nat → Nat
  | balance, [] => balance
  | balance, cost :: rest => spendAll (spend balance cost) rest

-- >>> GAP helpers (core): state and prove the fact about one payment that the step needs.
/-- One payment never raises the balance. It needs no hypothesis: a refused payment leaves the
balance as it was, and a paid one takes something away. -/
theorem spend_le (balance cost : Nat) : spend balance cost ≤ balance := by
  by_cases hc : cost ≤ balance
  · rw [spend, ite_eq_left hc]
    omega
  · rw [spend, ite_eq_right hc]
    omega
-- <<< GAP helpers

/-- A day of purchases never leaves the wallet with more than it started with. -/
theorem spendAll_le (balance : Nat) (costs : List Nat) : spendAll balance costs ≤ balance := by
  -- >>> GAP g1 (core): induction on costs, generalizing balance; your lemma takes the step.
  induction costs generalizing balance with
  | nil =>
    rw [spendAll]
    omega
  | cons cost rest ih =>
    have h1 := ih (spend balance cost)
    have h2 := spend_le balance cost
    rw [spendAll]
    omega
  -- <<< GAP g1

end Withdrawals
