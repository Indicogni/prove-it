-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PeakFastTrue
Maintainer evidence for `VERDICTS.toml` (not a learner file, not a fixture): pull request 1's
statement is true. The helper inducts with `generalizing best` and splits on the comparisons.
The dashboard computes the hottest reading of every log. `peak` (copied from the sensor module)
calls itself before it compares, so it keeps one unfinished comparison per reading. `peakFast`
carries the hottest reading so far in an argument instead, and `peakFast_eq` says the two agree.
-/
namespace PeakFastTrue

/-- The hottest reading of a log; 0 for an empty log. Copied unchanged from the sensor module. -/
def peak (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | x :: rest => if peak rest < x then x else peak rest

/-- The hottest reading so far is `best`; look at the rest of the log. -/
def peakGo (best : Nat) (xs : List Nat) : Nat :=
  match xs with
  | [] => best
  | x :: rest => peakGo (if best < x then x else best) rest

/-- The fast version: start with 0, as `peak` does for an empty log. -/
def peakFast (xs : List Nat) : Nat := peakGo 0 xs

/-- The loop ends at the larger of `best` and the peak of the rest. -/
theorem peakGo_eq (best : Nat) (xs : List Nat) :
    peakGo best xs = if best < peak xs then peak xs else best := by
  induction xs generalizing best with
  | nil =>
    simp [peakGo, peak]
  | cons x rest ih =>
    unfold peakGo peak
    rw [ih]
    by_cases h1 : best < x <;> by_cases h2 : peak rest < x <;> by_cases h3 : best < peak rest <;>
      by_cases h4 : x < peak rest <;> simp [h1, h2, h3, h4] <;> omega

/-- The fast version computes the same peak, for every log. -/
theorem peakFast_eq (xs : List Nat) : peakFast xs = peak xs := by
  unfold peakFast
  rw [peakGo_eq]
  by_cases h : 0 < peak xs
  · simp [h]
  · simp [h]
    omega

end PeakFastTrue
