-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Sugar
Warm-up for lesson 43-01. Three statements written with notation from the spine. Each one stands
for a term with more structure than its text shows, and the first move of each proof comes from
that term, not from the text. The file says nothing about integers in `ne_flip`, or about
`clamp` beyond what its definition says.
-/
namespace Sugar

/-- The clamp of chapter 00: below `lo` gives `lo`, above `hi` gives `hi`, otherwise `x`. -/
def clamp (lo hi x : Int) : Int :=
  if x < lo then lo else if hi < x then hi else x

/-- If `a` differs from `b`, then `b` differs from `a`. The hypothesis and the goal each hide an
arrow: where is each one? -/
theorem ne_flip (a b : Nat) (h : a ≠ b) : b ≠ a := by
  -- >>> GAP g1 (warm-up): introduce what the goal's `≠` hides, then use `h` as the arrow it is.
  intro hba
  apply h
  rw [hba]
  -- <<< GAP g1

/-- One and two differ, so two and one differ. -/
theorem ne_flip_witness : 2 ≠ 1 := ne_flip 1 2 (by decide)

/-- Three does not divide thirteen. -/
theorem three_not_dvd : ¬ 3 ∣ 13 := by
  -- >>> GAP g2 (warm-up): introduce the hypothesis that `¬` hides, then finish.
  intro h
  omega
  -- <<< GAP g2

/-- The clamp, written as the function that `if … then … else` stands for. -/
theorem clamp_eq_ite (lo hi x : Int) :
    clamp lo hi x = ite (x < lo) lo (ite (hi < x) hi x) := by
  -- >>> GAP g3 (warm-up): one tactic: the two sides are the same term.
  rfl
  -- <<< GAP g3

end Sugar
