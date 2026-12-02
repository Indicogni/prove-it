-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes moved from the shipped `review/check.toml` (answer-leak lint).
  CP3-M review (AUTHORING §7.11, §5.1 kind 7): one flaw, a hypothesis that can never hold, through
  a junk value. The teammate's `Overdrawn b w` is `b - w < 0` on natural numbers, where `-`
  stops at 0 (lessons 12-03, 31-01), so no pair meets it; `omega` closes `shortfall_bounds` from
  `h` alone, and the linter names `hw` as unused. Under the pull request the course adds
  `overdrawn_examples` (asking for more than the balance, by any number of cents, overdraws it,
  whatever the balance; asking for no more than the balance does not, whatever the balance), whose
  GAP is the starter's `sorry`, so `expect` names it. Accepted fixes: `b < w`, or the teammate's own idea with
  the cast in place, `(b : ℤ) - w < 0` (31-02); both prove `overdrawn_examples` and the bound, now
  with `hw` used. Its first part is for every balance and every excess, so a definition that
  lists pairs fails it (`vacuity/extra/ListsThePair.lean`). Its second part is for every balance
  too, so `≤` for `<` fails it at `k = 0`, and so does a definition that agrees with `b < w` only
  where `shortfall_bounds` looks, `w ≤ 500` (`vacuity/extra/Above500.lean`: `b < w ∨ 500 < w`
  makes 600 from 1000 overdrawn); concrete pairs alone left that reading passing.
  The teammate's proof stays correct after the fix: the only change is in `s1`. Interleaves 12-02
  (vacuity, witness, the linter clue), 12-03 and 31-01 (truncated subtraction, a junk value), 31-02
  (a cast placed before the subtraction), 07-05 and 31-03 (`omega` reads casts from ℕ to ℤ).
  Policy: the CP3-M step of the math paths.
-/
namespace Shortfall.Hidden
open Shortfall

/-- Witness: 5 cents from a balance of 3 meets both hypotheses of `shortfall_bounds`. -/
-- @lesson 12-02
theorem shortfall_bounds_witness : 0 < ((5 : ℕ) : ℤ) - (3 : ℕ) ∧ ((5 : ℕ) : ℤ) - (3 : ℕ) ≤ 500 :=
  shortfall_bounds 3 5 (overdrawn_examples.1 3 1) (by decide)

end Shortfall.Hidden
