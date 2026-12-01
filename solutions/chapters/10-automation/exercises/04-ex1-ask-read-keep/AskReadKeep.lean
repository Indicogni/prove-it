-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AskReadKeep
Warm-up for lesson 10-04: ask `try?`, read its list, keep a call. Two goals about two small
definitions of a retry schedule: the total wait of a schedule, and the wait before one retry.
`try?` itself is turned off in the check, so the proof you hand in is one you chose. It leaves
out why each goal holds; EXPLAIN IT asks for that.
-/
namespace AskReadKeep

/-- The total wait of a schedule: the sum of its delays, in milliseconds. -/
def totalWait : List Nat → Nat
  | [] => 0
  | d :: ds => d + totalWait ds

/-- The wait before retry number `attempt`: 100 ms for the first three tries, then 1000 ms. -/
def waitMs (attempt : Nat) : Nat := if attempt < 3 then 100 else 1000

/-- Two delays in front of a schedule add both to its total, in either order. -/
theorem totalWait_two (a b : Nat) (ds : List Nat) :
    totalWait (a :: b :: ds) = totalWait ds + b + a := by
  -- >>> GAP g1 (warm-up): a proof chosen from try?'s list, read and shrunk until you can read it.
  grind only [totalWait]
  -- <<< GAP g1

/-- From the fourth try on, the wait is 1000 ms. -/
theorem waitMs_late (attempt : Nat) (h : 3 ≤ attempt) : waitMs attempt = 1000 := by
  -- >>> GAP g2 (warm-up): a proof chosen from try?'s list, read and shrunk until you can read it.
  grind only [waitMs]
  -- <<< GAP g2

/-- Witness: `waitMs_late` at the fifth try, whose hypothesis `3 ≤ 4` holds. -/
theorem waitMs_late_witness : waitMs 4 = 1000 :=
  waitMs_late 4 (by decide)

end AskReadKeep
