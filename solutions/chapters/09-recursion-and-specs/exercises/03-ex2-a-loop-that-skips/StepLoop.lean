-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StepLoop
Core exercise (code lens) for lesson 09-03. `sumFrom`, with its decrease lemma and one fact
proved through its equation, is the model, complete. `countStep` is a loop that skips `k` numbers
at every step. Adapt the model: prove that its measure shrinks, then prove what it returns once
the counter has passed the bound. Nothing here says how fast the loop runs.
-/
namespace StepLoop

/-- The model's decrease lemma: the steps left, `n - i`, shrink when the counter moves up by one. -/
theorem steps_left_shrink (i n : Nat) (h : i < n) : n - (i + 1) < n - i := by
  omega

/-- The model: `sumFrom i n` is `i + (i + 1) + … + (n - 1)`, or 0 when `i` is at least `n`. -/
def sumFrom (i n : Nat) : Nat :=
  if i < n then i + sumFrom (i + 1) n else 0
termination_by n - i
decreasing_by exact steps_left_shrink i n (by assumption)

/-- The model's fact: started at the bound, the loop adds nothing. -/
theorem sumFrom_self (n : Nat) : sumFrom n n = 0 := by
  rw [sumFrom]
  split
  · omega
  · rfl

/-- The steps left, `n - i`, shrink when the counter jumps from `i` to `i + k + 1`. -/
theorem skip_shrinks (k i n : Nat) (h : i < n) : n - (i + k + 1) < n - i := by
  -- >>> GAP g1 (core): prove that the steps left shrink, as in steps_left_shrink.
  omega
  -- <<< GAP g1

/-- `countStep k i n` counts the numbers `i`, `i + k + 1`, `i + 2 * (k + 1)`, … that are below
`n`: a loop whose counter skips `k` numbers at every step. -/
def countStep (k i n : Nat) : Nat :=
  if i < n then 1 + countStep k (i + k + 1) n else 0
termination_by n - i
decreasing_by exact skip_shrinks k i n (by assumption)

#guard countStep 0 0 5 == 5
#guard countStep 2 0 10 == 4
#guard countStep 1 3 3 == 0

/-- Once the counter is at or past the bound, the loop counts nothing. -/
theorem countStep_past (k i n : Nat) (h : n ≤ i) : countStep k i n = 0 := by
  -- >>> GAP g2 (core): adapt the proof of sumFrom_self.
  rw [countStep]
  split
  · omega
  · rfl
  -- <<< GAP g2

/-- Witness: `skip_shrinks` at `k := 2`, `i := 0` and `n := 10`, where its hypothesis holds. -/
theorem skip_shrinks_witness : 10 - (0 + 2 + 1) < 10 - 0 :=
  skip_shrinks 2 0 10 (by decide)

/-- Witness: `countStep_past` at `k := 2`, `i := 12` and `n := 10`, where its hypothesis holds. -/
theorem countStep_past_witness : countStep 2 12 10 = 0 :=
  countStep_past 2 12 10 (by decide)

end StepLoop
