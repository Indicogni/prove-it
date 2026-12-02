-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# RunningSums
Core item for lesson 34-02. You write the statement `SumsTo f g`: "for every `n`, `g n` is the
total `f 0 + f 1 + … + f (n - 1)`", the running total of `f`. The locked theorems test it: it must
accept `doubled` with `pairsTotal` and every constant `c` with `n * c`, and reject two wrong
totals. Two more theorems say what any running total must do at 0 and from one `n` to the next.
Natural numbers only.
-/
namespace RunningSums

/-- The doubled numbers `0, 2, 4, …`. -/
def doubled (i : ℕ) : ℕ := 2 * i

/-- `n * (n - 1)`, with `ℕ` subtraction. -/
def pairsTotal (n : ℕ) : ℕ := n * (n - 1)

/-- `n * (n + 1)`. -/
def oneTooFar (n : ℕ) : ℕ := n * (n + 1)

-- >>> GAP s1 (core): for every n, g n is f 0 + … + f (n - 1).
def SumsTo (f g : ℕ → ℕ) : Prop :=
  sorry -- GAP
-- <<< GAP s1

/-- The running total of `doubled` is `pairsTotal`. -/
theorem holds_ref : SumsTo doubled pairsTotal := by
  -- >>> GAP g1 (core): fix n, then induction; ℕ subtraction needs a case split on k.
  sorry -- GAP
  -- <<< GAP g1

/-- The running total of a constant `c` is `n * c`, for every `c`. -/
theorem holds_const (c : ℕ) : SumsTo (fun _ => c) (fun n => n * c) := by
  -- >>> GAP g2 (core): a sum of n copies of c; no induction needed.
  sorry -- GAP
  -- <<< GAP g2

/-- `oneTooFar` is not the running total of `doubled`. -/
theorem kills_off_by_one : ¬ SumsTo doubled oneTooFar := by
  -- >>> GAP g3 (core): use your statement at one small n where the two disagree.
  sorry -- GAP
  -- <<< GAP g3

/-- `(n + 1) * (c + 1)` is not the running total of the constant `c + 1`, for any `c`. -/
theorem kills_family (c : ℕ) : ¬ SumsTo (fun _ => c + 1) (fun n => (n + 1) * (c + 1)) := by
  -- >>> GAP g4 (core): which n gives an empty sum?
  sorry -- GAP
  -- <<< GAP g4

/-- Every running total starts at 0. -/
theorem at_zero (f g : ℕ → ℕ) (h : SumsTo f g) : g 0 = 0 := by
  -- >>> GAP g5 (core): your statement at n = 0.
  sorry -- GAP
  -- <<< GAP g5

/-- Every running total grows by `f n` from `n` to `n + 1`. -/
theorem step (f g : ℕ → ℕ) (h : SumsTo f g) (n : ℕ) : g (n + 1) = g n + f n := by
  -- >>> GAP g6 (core): write both values of g as sums, then peel.
  sorry -- GAP
  -- <<< GAP g6

end RunningSums
