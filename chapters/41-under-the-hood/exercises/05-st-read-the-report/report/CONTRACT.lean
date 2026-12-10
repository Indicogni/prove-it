-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TallyContract
The agreed statements for item 41-05-st: a vote tally that counts how many ballots name a
candidate. Every proof is `sorry` on purpose: a teammate was asked to prove both theorems, and
`report/TallyPR.lean` is what came back. The file says nothing about how ballots are collected.
-/
namespace TallyContract

/-- The number of ballots in `bs` that name candidate `c`. -/
def tally (c : Nat) : List Nat → Nat
  | [] => 0
  | b :: bs => (if b = c then 1 else 0) + tally c bs

/-- A candidate never gets more votes than there are ballots. -/
theorem tally_le_length (c : Nat) (bs : List Nat) : tally c bs ≤ bs.length := by
  sorry

/-- Counting two piles of ballots separately gives the same total as counting them together. -/
theorem tally_append (c : Nat) (xs ys : List Nat) :
    tally c (xs ++ ys) = tally c xs + tally c ys := by
  sorry

end TallyContract
