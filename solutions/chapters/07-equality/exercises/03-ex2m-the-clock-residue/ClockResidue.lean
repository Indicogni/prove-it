-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClockResidue
Core exercise (math lens) 07-03-ex2m. A residue modulo `n` is given by its least non-negative
representative: a number `val` with a proof that `val < n` (the course's own structure; Lean's
library has `Fin n`, and `Residue 0` is empty). On a clock, `n = 12`. The type of a residue mentions
`n`, so rewriting the residue leaves the old one behind; rewrite the goal instead. Nothing here
adds residues or reduces a number modulo `n`.
-/
namespace ClockResidue

/-- A residue modulo `n`, as its least non-negative representative: a value with a proof that it is below `n`.
The type mentions `n`, so `Residue 12` and `Residue n` are different types. -/
structure Residue (n : Nat) where
  val : Nat
  lt : val < n

/-- On a clock of `n = 12` hours, every residue is below 12. -/
theorem residue_lt (n : Nat) (h : n = 12) (r : Residue n) : r.val < 12 := by
  -- >>> GAP g1 (core): make the goal mention `n`, then hand over the residue's own bound.
  rw [← h]
  exact r.lt
  -- <<< GAP g1

/-- The residue 11 is the last hour: one more is the modulus itself. -/
theorem residue_last (n : Nat) (h : n = 12) (r : Residue n) (hr : r.val = 11) :
    r.val + 1 = n := by
  -- >>> GAP g2 (core): rewrite the goal with the two equations until both sides are numbers.
  rw [hr, h]
  -- <<< GAP g2

/-- Two concrete residues modulo 12 for the witnesses: 5 and 11. Each bound is `decide`. -/
def fiveOClock : Residue 12 := ⟨5, by decide⟩

def elevenOClock : Residue 12 := ⟨11, by decide⟩

/-- Witnesses: each theorem applied to the modulus 12 and a concrete residue, one proof per
hypothesis. -/
theorem residue_lt_witness : fiveOClock.val < 12 :=
  residue_lt 12 (by decide) fiveOClock

theorem residue_last_witness : elevenOClock.val + 1 = 12 :=
  residue_last 12 (by decide) elevenOClock (by decide)

end ClockResidue
