-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PageCount
Gate 12. Part A: a results page shows 10 rows, and `pagesNeeded n` is the number of pages it takes
to show `n` rows. You write `spec`, the statement of what such a function must do, and prove it
for `pagesNeeded`. Your statement is graded by the wrong versions of `pagesNeeded` it rejects.
Part B, "then fix one": the statement of pull request 1 (`audit/pr1/Ledger.lean`), locked, with
your own proof in place of the one the pull request shipped.
-/
namespace PageCount

/-- How many pages of 10 rows it takes to show n rows. -/
def pagesNeeded (n : Nat) : Nat := (n + 10) / 10

namespace FixLedger

/-- Copied from pull request 1: take `amt` from `bal` if there is enough; otherwise refuse with
`none`. -/
def tryWithdraw (bal amt : Nat) : Option Nat :=
  if amt ≤ bal then some (bal - amt) else none

/-- Copied from pull request 1, so the copy is faithful. The grader holds `overdraft_detected` to
the standard axioms, so a proof that uses this declaration does not pass. -/
axiom withdraw_refuses (bal amt : Nat) : tryWithdraw bal amt = none → bal < amt

end FixLedger

-- >>> GAP helpers (optional): your own definitions and lemmas
-- <<< GAP helpers

/-! ## Part A: write the statement -/

-- >>> GAP s1 (gate): enough pages for every row, and no page left empty
def spec (f : Nat → Nat) : Prop :=
  ∀ n : Nat, n ≤ 10 * f n ∧ 10 * f n < n + 10
-- <<< GAP s1

theorem spec_ref : spec pagesNeeded := by
  -- >>> GAP g1 (gate): prove your statement for `pagesNeeded`
  intro n
  unfold pagesNeeded
  omega
  -- <<< GAP g1

/-! ## Part B: fix pull request 1 -/

namespace FixLedger

theorem overdraft_detected (bal a b r : Nat) (h1 : tryWithdraw bal a = some r)
    (h2 : tryWithdraw r b = none) : bal < a + b := by
  -- >>> GAP g2 (gate): the same statement, proved without `withdraw_refuses`
  unfold tryWithdraw at h1 h2
  by_cases ha : a ≤ bal
  · by_cases hb : b ≤ r
    · simp [hb] at h2
    · simp [ha] at h1
      omega
  · simp [ha] at h1
  -- <<< GAP g2

end FixLedger

end PageCount
