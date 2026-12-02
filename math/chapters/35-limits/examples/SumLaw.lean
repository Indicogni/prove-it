-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# SumLaw
Lesson 35-02's worked proofs: three limit laws, each proved from the chapter's definition with no
library fact about limits. If `a` tends to `A` and `b` tends to `B`, does `a n + b n` tend to
`A + B`? Each sequence makes a promise for a tolerance you choose. Which tolerance does the proof
ask each one for, and from which index on are both promises in force at once?
-/
namespace SumLaw

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The sum law: if `a` tends to `A` and `b` tends to `B`, then `a n + b n` tends to `A + B`. -/
theorem tendsTo_add {a b : ℕ → ℝ} {A B : ℝ} (ha : TendsTo a A) (hb : TendsTo b B) :
    TendsTo (fun n => a n + b n) (A + B) := by
  intro ε hε -- @at s1
  obtain ⟨N₁, hN₁⟩ := ha (ε / 2) (half_pos hε) -- @at s2
  obtain ⟨N₂, hN₂⟩ := hb (ε / 2) (half_pos hε) -- @at s3
  clear ha hb hε -- @at s4
  use max N₁ N₂ -- @at s5
  intro n hn -- @at s6
  change abs (a n + b n - (A + B)) < ε -- @at s7
  obtain ⟨hn₁, hn₂⟩ := max_le_iff.mp hn -- @at s8
  specialize hN₁ n hn₁ -- @at s9
  specialize hN₂ n hn₂ -- @at s10
  clear hn hn₁ hn₂ -- @at s11
  have e : a n + b n - (A + B) = (a n - A) + (b n - B) := by ring -- @at s12
  rw [e] -- @at s13
  linarith [abs_add_le (a n - A) (b n - B)] -- @at s14

/-- The constant law: the sequence `c, c, c, …` tends to `c`. -/
theorem tendsTo_const (c : ℝ) : TendsTo (fun _ => c) c := by
  intro ε hε -- @at c1
  use 0 -- @at c2
  intro n hn -- @at c3
  rw [sub_self, abs_zero] -- @at c4
  exact hε -- @at c5

/-- The scalar law: if `a` tends to `A`, then `c * a n` tends to `c * A`, for every real `c`. -/
theorem tendsTo_const_mul {a : ℕ → ℝ} {A : ℝ} (c : ℝ) (ha : TendsTo a A) :
    TendsTo (fun n => c * a n) (c * A) := by
  intro ε hε -- @at m1
  have hc : 0 < abs c + 1 := by positivity -- @at m2
  obtain ⟨N, hN⟩ := ha (ε / (abs c + 1)) (div_pos hε hc) -- @at m3
  clear ha -- @at m4
  use N -- @at m5
  intro n hn -- @at m6
  change abs (c * a n - c * A) < ε -- @at m7
  specialize hN n hn -- @at m8
  clear hn -- @at m9
  have e : c * a n - c * A = c * (a n - A) := by ring -- @at m10
  rw [e, abs_mul] -- @at m11
  calc abs c * abs (a n - A) ≤ abs c * (ε / (abs c + 1)) := by gcongr -- @at m12
    _ < (abs c + 1) * (ε / (abs c + 1)) := by gcongr; linarith -- @at m13
    _ = ε := by field_simp -- @at m14

end SumLaw
