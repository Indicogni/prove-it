-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuotaFix
The quota check of lesson 01-02, as two functions. A gateway keeps each customer's remaining
tokens. `canCharge` must refuse a request that costs more than what remains, and `charge` must
take the cost off the balance only when the request is allowed. On `Nat`, subtraction stops at
zero, so checking `remaining - cost` after the subtraction cannot see the problem: compare first.
-/
namespace QuotaFix

/-- `atMost a b` answers the question "is `a` at most `b`?" as a `Bool`: `true` when `a ≤ b`
(read "a is at most b"), `false` when `a` is larger. -/
def atMost (a b : Nat) : Bool := a ≤ b

/-- Whether a customer with `remaining` tokens may make a request that costs `cost` tokens: `true`
when the cost is at most what remains, `false` when it is more. -/
def canCharge (remaining cost : Nat) : Bool :=
  -- >>> GAP g1 (core): true exactly when cost is at most remaining
  atMost cost remaining
  -- <<< GAP g1

/-- The balance after a request: `remaining` minus `cost` when the request is allowed, and
`remaining` unchanged when the cost is more than what remains. -/
def charge (remaining cost : Nat) : Nat :=
  -- >>> GAP g2 (core): subtract only when the request is allowed; otherwise keep the balance
  if canCharge remaining cost then remaining - cost else remaining
  -- <<< GAP g2

end QuotaFix
