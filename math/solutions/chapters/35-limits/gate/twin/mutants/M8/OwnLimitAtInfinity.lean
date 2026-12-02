-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# OwnLimitAtInfinity
Gate 35 twin: write the definition of "the function `f` converges to `L` as `x` grows without
bound" from the prose in the README, then prove what it should say about three named functions
and every constant function, the product law by hand, and that your definition agrees with
Mathlib's `Filter.Tendsto`. The input is now a real number, not an index: what plays the role of
the threshold?
-/
namespace OwnLimitAtInfinity

/-! Real division and `Int.fract` have no compiled code, so the three functions are marked
`noncomputable`: `noncomputable section` … `end` does for every definition between them what
`noncomputable def` does for one. -/
noncomputable section

/-- The decay curve 1 / (x * x + 1): 1 at `x = 0`, 1/2 at `x = 1`, 1/5 at `x = 2`. -/
def decay (x : ℝ) : ℝ := 1 / (x * x + 1)

/-- The ramp: the identity function on the reals. -/
def ramp (x : ℝ) : ℝ := x

/-- The sawtooth wave: the fractional part of `x`, `x - ⌊x⌋`, which climbs from 0 towards 1 on
every interval between two integers and drops back to 0 at each integer. -/
def wave (x : ℝ) : ℝ := Int.fract x

end

/-- `ConvergesAtTop f L`, read "f converges to L at infinity": the values of `f : ℝ → ℝ` converge
to the real number `L` as the input grows without bound, as the README's requirement says it in
prose. -/
-- >>> GAP s1 (gate): define "f converges to L at infinity" from the prose in the README.
def ConvergesAtTop (f : ℝ → ℝ) (L : ℝ) : Prop :=
  ∀ ε > 0, ∃ M : ℝ, ∀ x ≥ M, abs (f x - L) ≤ ε
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
theorem myBridge (f : ℝ → ℝ) (L : ℝ) :
    ConvergesAtTop f L ↔ Filter.Tendsto f Filter.atTop (nhds L) := by
  rw [Metric.tendsto_atTop]
  constructor
  · intro h ε hε
    obtain ⟨M, hM⟩ := h (ε / 2) (half_pos hε)
    use M
    intro x hx
    rw [Real.dist_eq]
    have h₁ := hM x hx
    linarith
  · intro h ε hε
    obtain ⟨M, hM⟩ := h ε hε
    use M
    intro x hx
    have h₁ := hM x hx
    rw [Real.dist_eq] at h₁
    exact le_of_lt h₁

theorem myProduct {f g : ℝ → ℝ} {A B : ℝ} (hf : ConvergesAtTop f A)
    (hg : ConvergesAtTop g B) : ConvergesAtTop (fun x => f x * g x) (A * B) := by
  have h := tendsto_finsetProd (Finset.univ : Finset Bool)
    (f := fun i x => cond i (f x) (g x)) (a := fun i => cond i A B)
    (fun i _ => by
      cases i
      · exact (myBridge g B).mp hg
      · exact (myBridge f A).mp hf)
  simp only [Fintype.prod_bool] at h
  exact (myBridge _ _).mpr h
-- <<< GAP helpers

/-! ## Your definition, tested on functions whose answer you know -/

/-- The decay curve converges to 0 at infinity. -/
theorem holds_decay : ConvergesAtTop decay 0 := by
  -- >>> GAP g1 (gate): 1 / (x * x + 1) converges to 0 at infinity.
  intro ε hε
  use max 1 (1 / ε)
  intro x hx
  obtain ⟨h1, h2⟩ := max_le_iff.mp hx
  rw [decay, sub_zero, abs_of_pos (by positivity)]
  rw [div_le_iff₀ (by positivity)]
  rw [div_le_iff₀ hε] at h2
  nlinarith
  -- <<< GAP g1

/-- Every constant function converges to its value. -/
theorem holds_const (c : ℝ) : ConvergesAtTop (fun _ => c) c := by
  -- >>> GAP g2 (gate): the constant function c converges to c.
  intro ε hε
  use 0
  intro x hx
  rw [sub_self, abs_zero]
  exact le_of_lt hε
  -- <<< GAP g2

/-- The ramp converges to no real number. -/
theorem kills_ramp (L : ℝ) : ¬ ConvergesAtTop ramp L := by
  -- >>> GAP g3 (gate): the ramp does not converge to L.
  intro h
  obtain ⟨M, hM⟩ := h 1 one_pos
  have h₁ := hM (max M (L + 2)) (le_max_left M (L + 2))
  have h₂ := le_max_right M (L + 2)
  rw [ramp, abs_le] at h₁
  obtain ⟨_, h₁b⟩ := h₁
  linarith
  -- <<< GAP g3

/-- The sawtooth wave converges to no real number. -/
theorem kills_wave (L : ℝ) : ¬ ConvergesAtTop wave L := by
  -- >>> GAP g4 (gate): the sawtooth wave does not converge to L.
  intro h
  obtain ⟨M, hM⟩ := h (1 / 8) (by norm_num)
  have hc : M ≤ ((Int.ceil M : ℤ) : ℝ) := Int.le_ceil M
  have h₁ := hM ((Int.ceil M : ℤ) : ℝ) hc
  have h₂ := hM (((Int.ceil M : ℤ) : ℝ) + 1 / 2) (by linarith)
  rw [wave, Int.fract_intCast] at h₁
  rw [wave, Int.fract_intCast_add, Int.fract_eq_self.mpr (by norm_num)] at h₂
  rw [abs_le] at h₁ h₂
  obtain ⟨h₁a, h₁b⟩ := h₁
  obtain ⟨h₂a, h₂b⟩ := h₂
  linarith
  -- <<< GAP g4

/-- The decay curve does not converge to 1. -/
theorem kills_wrong_limit : ¬ ConvergesAtTop decay 1 := by
  -- >>> GAP g5 (gate): 1 / (x * x + 1) does not converge to 1.
  intro h
  obtain ⟨M, hM⟩ := h (1 / 2) (by norm_num)
  have h₁ := hM (max M 2) (le_max_left M 2)
  have h₂ := le_max_right M 2
  rw [decay, abs_le] at h₁
  obtain ⟨h₁a, _⟩ := h₁
  have hsmall : 1 / (max M 2 * max M 2 + 1) < 1 / 2 := by
    rw [div_lt_iff₀ (by positivity)]
    nlinarith
  linarith
  -- <<< GAP g5

/-- A function that converges to `L` at infinity has, from some input on, every value less than 1
away from `L`. -/
theorem necessary {f : ℝ → ℝ} {L : ℝ} (h : ConvergesAtTop f L) :
    ∃ M, ∀ x ≥ M, |f x - L| < 1 := by
  -- >>> GAP g6 (gate): from some input on, every value is less than 1 away from L.
  obtain ⟨M, hM⟩ := h (1 / 2) (by norm_num)
  use M
  intro x hx
  have h₁ := hM x hx
  linarith
  -- <<< GAP g6

/-! ## The bridge, and the product law by hand -/

/-- The bridge: your definition and Mathlib's say the same thing about every function on the
reals. -/
theorem bridge (f : ℝ → ℝ) (L : ℝ) :
    ConvergesAtTop f L ↔ Filter.Tendsto f Filter.atTop (nhds L) := by
  -- >>> GAP g7 (gate): your definition holds exactly when Mathlib's does.
  rw [Metric.tendsto_atTop]
  constructor
  · intro h ε hε
    obtain ⟨M, hM⟩ := h (ε / 2) (half_pos hε)
    use M
    intro x hx
    rw [Real.dist_eq]
    have h₁ := hM x hx
    linarith
  · intro h ε hε
    obtain ⟨M, hM⟩ := h ε hε
    use M
    intro x hx
    have h₁ := hM x hx
    rw [Real.dist_eq] at h₁
    exact le_of_lt h₁
  -- <<< GAP g7

/-- The product law: if `f` converges to `A` and `g` converges to `B` at infinity, then
`f x * g x` converges to `A * B`. Prove it from your definition, by hand, without `bridge`. -/
theorem product_law {f g : ℝ → ℝ} {A B : ℝ} (hf : ConvergesAtTop f A)
    (hg : ConvergesAtTop g B) : ConvergesAtTop (fun x => f x * g x) (A * B) := by
  -- >>> GAP g8 (gate): the products converge to the product of the limits.
  exact myProduct hf hg
  -- <<< GAP g8

end OwnLimitAtInfinity
