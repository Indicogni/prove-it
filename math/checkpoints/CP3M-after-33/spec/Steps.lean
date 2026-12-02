-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.IntervalCases
/-!
# Steps
Checkpoint CP3-M, blank-page item. A sequence of natural numbers is a function `a : ℕ → ℕ`. The
README says in words when a number `d` is *the step* of a sequence. Write that definition as
`StepOf`, then prove the theorems below it: four sequences whose step you know, a family of them,
three wrong steps, a sequence with no step at all, a family of wrong steps, and three
consequences.
-/
namespace Steps

/-- `StepOf a d`: `d` is the step of the sequence `a`, in the sense of the README's prose. -/
-- >>> GAP s1 (gate): write the definition from the README's prose.
def StepOf (a : ℕ → ℕ) (d : ℕ) : Prop :=
  sorry -- GAP
-- <<< GAP s1


/-- The cube of `n`, plus twice `n`: 0, 3, 12, 33, 72, … -/
def cubic (n : ℕ) : ℕ := n ^ 3 + 2 * n

/-- Four times `n`, plus 6: 6, 10, 14, 18, … -/
def evens (n : ℕ) : ℕ := 4 * n + 6

/-- The natural numbers themselves: 0, 1, 2, 3, … -/
def naturals (n : ℕ) : ℕ := n

/-- Each term twice: 6, 6, 10, 10, 14, 14, … -/
def pairs (n : ℕ) : ℕ := 4 * (n / 2) + 6

/-- The sequence that is 0 everywhere: 0, 0, 0, … -/
def zeros (_ : ℕ) : ℕ := 0

/-- The multiples of `c`, from `c` itself: c, 2c, 3c, … -/
def scaled (c n : ℕ) : ℕ := c * (n + 1)

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

/-- Every term of `cubic` is a multiple of 3, and no larger number divides every term. -/
theorem step_cubic : StepOf cubic 3 := by
  -- >>> GAP g1 (gate): prove it from your definition.
  sorry -- GAP
  -- <<< GAP g1

/-- The step of `evens` is 2. -/
theorem step_evens : StepOf evens 2 := by
  -- >>> GAP g2 (gate): prove it from your definition.
  sorry -- GAP
  -- <<< GAP g2

/-- The step of the natural numbers is 1. -/
theorem step_naturals : StepOf naturals 1 := by
  -- >>> GAP g3 (gate): prove it from your definition.
  sorry -- GAP
  -- <<< GAP g3

/-- The step of `pairs` is 2. -/
theorem step_pairs : StepOf pairs 2 := by
  -- >>> GAP g4 (gate): prove it from your definition.
  sorry -- GAP
  -- <<< GAP g4

/-- For every `c` above 0, the step of the multiples of `c` is `c`. -/
theorem step_scaled (c : ℕ) (hc : 0 < c) : StepOf (scaled c) c := by
  -- >>> GAP g5 (gate): prove it from your definition, for every c above 0.
  sorry -- GAP
  -- <<< GAP g5

/-- 1 is not the step of `cubic`. -/
theorem not_step_cubic_one : ¬ StepOf cubic 1 := by
  -- >>> GAP g6 (gate): refute it from your definition.
  sorry -- GAP
  -- <<< GAP g6

/-- 6 is not the step of `cubic`. -/
theorem not_step_cubic_six : ¬ StepOf cubic 6 := by
  -- >>> GAP g7 (gate): refute it from your definition.
  sorry -- GAP
  -- <<< GAP g7

/-- 4 is not the step of `evens`. -/
theorem not_step_evens_four : ¬ StepOf evens 4 := by
  -- >>> GAP g8 (gate): refute it from your definition.
  sorry -- GAP
  -- <<< GAP g8

/-- No number is the step of `zeros`. -/
theorem not_step_zeros (d : ℕ) : ¬ StepOf zeros d := by
  -- >>> GAP g9 (gate): refute it from your definition, for every d.
  sorry -- GAP
  -- <<< GAP g9

/-- For every `c` above 0, `c` is not the step of the multiples of `2 * c`. -/
theorem not_step_doubled (c : ℕ) (hc : 0 < c) : ¬ StepOf (scaled (2 * c)) c := by
  -- >>> GAP g10 (gate): refute it from your definition, for every c above 0.
  sorry -- GAP
  -- <<< GAP g10

/-- A sequence has at most one step. -/
theorem step_unique (a : ℕ → ℕ) (d e : ℕ) (hd : StepOf a d) (he : StepOf a e) : d = e := by
  -- >>> GAP g11 (gate): use your definition in hd and he.
  sorry -- GAP
  -- <<< GAP g11

/-- If `d` is above 0, divides every term, and is the first term, then `d` is the step. -/
theorem step_of_first (a : ℕ → ℕ) (d : ℕ) (h : ∀ n, d ∣ a n) (h0 : a 0 = d) (hd : 0 < d) :
    StepOf a d := by
  -- >>> GAP g12 (gate): prove it from your definition and the three hypotheses.
  sorry -- GAP
  -- <<< GAP g12

/-- The step of a sequence divides the sum of any two of its terms. -/
theorem step_dvd_add (a : ℕ → ℕ) (d : ℕ) (h : StepOf a d) (m n : ℕ) : d ∣ a m + a n := by
  -- >>> GAP g13 (gate): use your definition in h.
  sorry -- GAP
  -- <<< GAP g13

end Steps
