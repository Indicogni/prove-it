-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TipJar
Rep 06: `induction … generalizing`. A café adds up the tips of the day with a running total, the
way a loop with an accumulator does. Prove that the running total is the starting amount plus the
sum of the tips. The induction hypothesis you need is about every starting amount, not one.
-/
namespace TipJar

/-- Add the tips `ts` to the running total `acc`, one at a time. -/
def tally (acc : Nat) (ts : List Nat) : Nat :=
  match ts with
  | [] => acc
  | t :: rest => tally (acc + t) rest

/-- The sum of the tips, written the plain way. -/
def total (ts : List Nat) : Nat :=
  match ts with
  | [] => 0
  | t :: rest => t + total rest

/-- The running total is the start plus the sum of the tips, for every start. -/
theorem tally_eq (ts : List Nat) (acc : Nat) : tally acc ts = acc + total ts := by
  -- >>> GAP g1 (rep): induction on `ts`, with the starting amount generalized.
  induction ts generalizing acc with
  | nil => rfl
  | cons t rest ih =>
    show tally (acc + t) rest = acc + (t + total rest)
    rw [ih]
    omega
  -- <<< GAP g1

/-- Starting from 0, the running total is the sum. -/
theorem tally_zero (ts : List Nat) : tally 0 ts = total ts := by
  -- >>> GAP g2 (rep): use the general statement at 0.
  rw [tally_eq]
  omega
  -- <<< GAP g2

end TipJar
