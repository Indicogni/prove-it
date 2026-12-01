-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FeeCases
A fee with three tiers, written with `if`. `fun_cases` splits the proof along the branches of
`fee`: one case per branch. How many cases, and what does each one know? It says nothing about
whether the tiers are the right business rule.
-/
namespace FeeCases

/-- The fee for a payment: 5 under 100, 10 under 1000, 20 from 1000 on. -/
def fee (amount : Nat) : Nat :=
  if amount < 100 then 5 else if amount < 1000 then 10 else 20

/-- No payment costs more than 20. -/
theorem fee_le (amount : Nat) : fee amount ≤ 20 := by
  fun_cases fee amount -- @at s1 -- @safe
  · omega -- @at s2 -- @safe
  · omega -- @at s3 -- @safe
  · omega -- @at s4 -- @safe

/-- A payment of 1000 or more costs 20. Two of the three cases ask for a false equation: what
else do they know? -/
theorem fee_top (amount : Nat) (h : 1000 ≤ amount) : fee amount = 20 := by
  fun_cases fee amount -- @at t1 -- @safe
  · omega -- @at t2 -- @safe
  · omega -- @at t3 -- @safe
  · rfl -- @at t4 -- @safe

end FeeCases
