-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# Assembled
Lesson 35-02's assembled limits. Lesson 35-01 proved a limit with ε and N; here two limits are
assembled from laws proved once, with no new ε in sight. The laws hand back a limit written in
their own shape. Is that shape the number the statement asks for, and what closes the gap?
-/
namespace Assembled

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The reciprocal sequence `1, 1/2, 1/3, …`: the term with index `n` is `1 / (n + 1)`. -/
noncomputable def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

/-- The reciprocal sequence tends to `0` (lesson 35-01's worked proof). -/
theorem recip_tendsTo_zero : TendsTo recip 0 := by
  intro ε hε
  obtain ⟨N, hN⟩ := exists_nat_gt (1 / ε)
  use N
  intro n hn
  have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn
  rw [recip, sub_zero, abs_of_pos (by positivity)]
  rw [one_div_lt (by positivity) hε]
  linarith

/-- The constant law: the sequence `c, c, c, …` tends to `c`. -/
theorem tendsTo_const (c : ℝ) : TendsTo (fun _ => c) c := by
  intro ε hε
  use 0
  intro n hn
  rw [sub_self, abs_zero]
  exact hε

/-- The sum law: if `a` tends to `A` and `b` tends to `B`, then `a n + b n` tends to `A + B`. -/
theorem tendsTo_add {a b : ℕ → ℝ} {A B : ℝ} (ha : TendsTo a A) (hb : TendsTo b B) :
    TendsTo (fun n => a n + b n) (A + B) := by
  intro ε hε
  obtain ⟨N₁, hN₁⟩ := ha (ε / 2) (half_pos hε)
  obtain ⟨N₂, hN₂⟩ := hb (ε / 2) (half_pos hε)
  use max N₁ N₂
  intro n hn
  obtain ⟨hn₁, hn₂⟩ := max_le_iff.mp hn
  have h₁ := hN₁ n hn₁
  have h₂ := hN₂ n hn₂
  have e : a n + b n - (A + B) = (a n - A) + (b n - B) := by ring
  rw [e]
  linarith [abs_add_le (a n - A) (b n - B)]

/-- The scalar law: if `a` tends to `A`, then `c * a n` tends to `c * A`, for every real `c`. -/
theorem tendsTo_const_mul {a : ℕ → ℝ} {A : ℝ} (c : ℝ) (ha : TendsTo a A) :
    TendsTo (fun n => c * a n) (c * A) := by
  intro ε hε
  have hc : 0 < abs c + 1 := by positivity
  obtain ⟨N, hN⟩ := ha (ε / (abs c + 1)) (div_pos hε hc)
  use N
  intro n hn
  have h := hN n hn
  have e : c * a n - c * A = c * (a n - A) := by ring
  rw [e, abs_mul]
  calc abs c * abs (a n - A) ≤ abs c * (ε / (abs c + 1)) := by gcongr
    _ < (abs c + 1) * (ε / (abs c + 1)) := by gcongr; linarith
    _ = ε := by field_simp

/-- The running mean after one slow request: the first reading is 1000 ms and every later one is
120 ms, so the mean of the first `n + 1` readings is `(1000 + 120 * n) / (n + 1)` ms. It models
the arithmetic only: no clock, no rounding, no floating point. -/
noncomputable def spikeMean (n : ℕ) : ℝ := (1000 + 120 * (n : ℝ)) / ((n : ℝ) + 1)

/-- The mean is 120 ms plus 880 ms spread over the readings so far. -/
theorem spikeMean_eq : spikeMean = fun n => 120 + 880 * recip n := by
  funext n -- @at e1
  rw [spikeMean, recip] -- @at e2
  field_simp -- @at e3
  ring -- @at e4

/-- The running mean settles at 120 ms, assembled from three laws. -/
theorem spikeMean_tendsTo : TendsTo spikeMean 120 := by
  rw [spikeMean_eq] -- @at k1
  convert tendsTo_add (tendsTo_const 120) -- @at k2
    (tendsTo_const_mul 880 recip_tendsTo_zero) using 1
  ring -- @at k3

/-- A rational sequence `3, 5/2, 7/3, …`: the term with index `n` is `(2n + 3) / (n + 1)`. -/
noncomputable def ratSeq (n : ℕ) : ℝ := (2 * (n : ℝ) + 3) / ((n : ℝ) + 1)

/-- Each term is `2` plus a term of the reciprocal sequence. -/
theorem ratSeq_eq : ratSeq = fun n => 2 + recip n := by
  funext n -- @at q1
  rw [ratSeq, recip] -- @at q2
  field_simp -- @at q3
  ring -- @at q4

/-- The rational sequence tends to `2`, assembled from two laws. -/
theorem ratSeq_tendsTo : TendsTo ratSeq 2 := by
  rw [ratSeq_eq] -- @at r1
  convert tendsTo_add (tendsTo_const 2) recip_tendsTo_zero using 1 -- @at r2
  ring -- @at r3

end Assembled
