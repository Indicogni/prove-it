-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# FourCasesDraft
A teammate's draft for read-the-state item 34-05-st. The claim: for each `k` from 0 to 3, choosing
`k` of 3 things and then putting the chosen and the unchosen things in order gives every ordering
of all 3. `decide` alone refuses the claim. The draft splits `hk` with `fin_cases` and stops at one
case. Put the cursor on each `·` line: how many goals are there, and what stands in place of `k`
in each?
-/
namespace FourCasesDraft

/--
error: Expected type must not contain free variables
  Nat.choose 3 k * k.factorial * (3 - k).factorial = Nat.factorial 3

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
example (k : ℕ) (hk : k ∈ Finset.range 4) :
    (3 : ℕ).choose k * k.factorial * (3 - k).factorial = (3 : ℕ).factorial := by
  decide

theorem choose_mul_factorials_three (k : ℕ) (hk : k ∈ Finset.range 4) :
    (3 : ℕ).choose k * k.factorial * (3 - k).factorial = (3 : ℕ).factorial := by
  fin_cases hk -- @at f1
  · decide -- @at f2
  · decide -- @at f3
  · sorry -- @at f4
  · decide -- @at f5

end FourCasesDraft
