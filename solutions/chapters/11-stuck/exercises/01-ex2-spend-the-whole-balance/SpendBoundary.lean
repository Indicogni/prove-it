-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SpendBoundary
Core (code) for lesson 11-01. A wallet pays for a purchase when it holds enough credits, and
refuses it otherwise. A teammate wrote the payment as
`if cost < balance then balance - cost else balance`, and the promise `spend_ok` will not prove
for it. Find the input that breaks it, decide what is wrong, and write the payment so that both
promises hold.
-/
namespace SpendBoundary

/-- The balance after trying to pay `cost` from a wallet holding `balance`: paid when the wallet
holds enough, refused (balance unchanged) when it does not. A teammate's version:
`if cost < balance then balance - cost else balance`. -/
-- >>> GAP s1 (core): pay when the wallet holds enough credits, refuse otherwise.
def spend (balance cost : Nat) : Nat :=
  if cost ≤ balance then balance - cost else balance
-- <<< GAP s1

/-- A purchase the wallet can afford goes through: what is left, plus the cost, is what the
wallet held. -/
-- >>> GAP g1 (core): the hypothesis decides the `if`; then it is arithmetic.
theorem spend_ok (balance cost : Nat) (h : cost ≤ balance) :
    spend balance cost + cost = balance := by
  rw [spend, ite_eq_left h]
  omega
-- <<< GAP g1

/-- A purchase the wallet cannot afford is refused: the balance does not change. -/
-- >>> GAP g2 (core): show the condition of the `if` fails, then use it.
theorem spend_refused (balance cost : Nat) (h : balance < cost) :
    spend balance cost = balance := by
  have hc : ¬ cost ≤ balance := by omega
  rw [spend, ite_eq_right hc]
-- <<< GAP g2

/-- `spend_ok` at a purchase that costs exactly the balance. -/
theorem spend_ok_witness : spend 5 5 + 5 = 5 :=
  spend_ok 5 5 (by decide)

/-- `spend_refused` at a purchase that costs more than the balance. -/
theorem spend_refused_witness : spend 3 5 = 3 :=
  spend_refused 3 5 (by decide)

end SpendBoundary
