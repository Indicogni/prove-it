-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NeverGrowsMutant
`withdraw_never_grows` from lesson 12-03, on a scratch copy where `withdraw` is replaced by a wrong
answer: a withdrawal that empties the account whatever the request. Does the theorem still prove?
Does the guarded conservation law?
-/
namespace NeverGrowsMutant

/-- A wrong withdrawal: it empties the account, whatever the request. -/
def withdraw (_bal _amt : Nat) : Nat := 0

theorem withdraw_never_grows (bal amt : Nat) : withdraw bal amt ≤ bal := by
  unfold withdraw
  omega

theorem conserves_kills_empty :
    ¬ ∀ bal amt : Nat, amt ≤ bal → withdraw bal amt + amt = bal := by
  intro h
  have h1 := h 20 5 (by decide)
  contradiction

end NeverGrowsMutant
