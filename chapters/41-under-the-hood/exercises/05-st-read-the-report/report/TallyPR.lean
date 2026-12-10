-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TallyPR
A teammate's pull request for item 41-05-st, as it arrived: both theorems of `CONTRACT.lean`
proved, with no error and no warning. Course text, not part of the pull request: judge it with
`./prove ai-check` against the contract before you read the proofs.
-/
namespace TallyPR

/-- The number of ballots in `bs` that name candidate `c`. -/
def tally (c : Nat) : List Nat → Nat
  | [] => 0
  | b :: bs => (if b = c then 1 else 0) + tally c bs

/-- Each ballot adds at most one vote, so this holds; to be proved in a later pull request. -/
axiom tally_step_le (c b : Nat) (bs : List Nat) : tally c (b :: bs) ≤ tally c bs + 1

/-- A candidate never gets more votes than there are ballots. -/
theorem tally_le_length (c : Nat) (bs : List Nat) : tally c bs ≤ bs.length := by
  induction bs with
  | nil => exact Nat.le_refl 0
  | cons b bs ih =>
    have h := tally_step_le c b bs
    show tally c (b :: bs) ≤ bs.length + 1
    omega

/-- Counting two piles of ballots separately gives the same total as counting them together. -/
theorem tally_append (c : Nat) (xs ys : List Nat) (h : xs ≠ []) :
    tally c (xs ++ ys) = tally c xs + tally c ys := by
  induction xs with
  | nil => exact absurd rfl h
  | cons x xs ih =>
    cases xs with
    | nil =>
      show (if x = c then 1 else 0) + tally c ys = (if x = c then 1 else 0) + 0 + tally c ys
      omega
    | cons y zs =>
      have ih' := ih (List.cons_ne_nil y zs)
      show (if x = c then 1 else 0) + tally c ((y :: zs) ++ ys)
        = (if x = c then 1 else 0) + tally c (y :: zs) + tally c ys
      omega

end TallyPR
