-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
/-!
# SlopeBound
Mastery drill D2, math variant. A function on the real numbers has *slope at most `K`* (it is
*`K`-Lipschitz*) when no two inputs have outputs further apart than `K` times their own distance;
the README says it precisely. Write that definition as `Lip`, then prove the theorems below it:
functions that have such a bound, functions that have none, three rules for building new bounds
from old ones, and the consequence analysts use most: such a function is uniformly continuous.
-/
namespace SlopeBound

/-- `Lip K f`: the function `f` has slope at most `K`, in the sense of the README's prose. -/
-- >>> GAP s1 (gate): write the definition from the README's prose.
def Lip (K : ℝ) (f : ℝ → ℝ) : Prop :=
  ∀ x y : ℝ, |f x - f y| ≤ K * |x - y|
-- <<< GAP s1

/-- The line through (0, 1) with slope 3. -/
def line (x : ℝ) : ℝ := 3 * x + 1

/-- The square function. -/
def square (x : ℝ) : ℝ := x ^ 2

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
axiom tri (a b : ℝ) : |a + b| ≤ |a| + |b|
-- <<< GAP helpers

/-- Every affine function `a * x + b` has slope at most `|a|`. -/
theorem lip_affine (a b : ℝ) : Lip |a| (fun x => a * x + b) := by
  -- >>> GAP g1 (gate): prove it from your definition, for every a and b.
  intro x y
  have e : a * x + b - (a * y + b) = a * (x - y) := by ring
  rw [e, abs_mul]
  -- <<< GAP g1

/-- The absolute value has slope at most 1. -/
theorem lip_abs : Lip 1 (fun x => |x|) := by
  -- >>> GAP g2 (gate): prove it from your definition.
  intro x y
  rw [one_mul]
  exact abs_abs_sub_abs_le_abs_sub x y
  -- <<< GAP g2

/-- `line` has slope at most 3. -/
theorem lip_line : Lip 3 line := by
  -- >>> GAP g3 (gate): prove it from your definition.
  have h := lip_affine 3 1
  rw [abs_of_pos (show (0 : ℝ) < 3 by norm_num)] at h
  exact h
  -- <<< GAP g3

/-- `line` does not have slope at most 2. -/
theorem not_lip_line_two : ¬ Lip 2 line := by
  -- >>> GAP g4 (gate): refute it from your definition.
  intro h
  have h1 := h 1 0
  norm_num [line] at h1
  -- <<< GAP g4

/-- The absolute value does not have slope at most `1 / 2`. -/
theorem not_lip_abs_half : ¬ Lip (1 / 2) (fun x => |x|) := by
  -- >>> GAP g11 (gate): refute it from your definition.
  intro h
  have h1 := h 1 0
  norm_num at h1
  -- <<< GAP g11

/-- The square function has no slope bound at all. -/
theorem not_lip_square (K : ℝ) : ¬ Lip K square := by
  -- >>> GAP g5 (gate): refute it from your definition, for every K.
  intro h
  have hK : 0 ≤ |K| := abs_nonneg K
  have h1 := h (|K| + 1) 0
  simp only [square, sub_zero] at h1
  have e1 : (0 : ℝ) ^ 2 = 0 := by norm_num
  rw [e1, sub_zero, abs_of_nonneg (by positivity : (0 : ℝ) ≤ (|K| + 1) ^ 2),
    abs_of_nonneg (by positivity : (0 : ℝ) ≤ |K| + 1)] at h1
  have hKK : K ≤ |K| := le_abs_self K
  nlinarith
  -- <<< GAP g5

/-- A slope bound of a function that takes two different inputs is never negative. -/
theorem nonneg_of_lip (K : ℝ) (f : ℝ → ℝ) (h : Lip K f) (x y : ℝ) (hxy : x ≠ y) : 0 ≤ K := by
  -- >>> GAP g6 (gate): prove it for every function.
  have h1 := h x y
  have hpos : 0 < |x - y| := abs_pos.mpr (sub_ne_zero.mpr hxy)
  have h0 : 0 ≤ |f x - f y| := abs_nonneg _
  by_contra hK
  push Not at hK
  nlinarith
  -- <<< GAP g6

/-- A larger number is a slope bound too. -/
theorem lip_mono (K L : ℝ) (f : ℝ → ℝ) (h : Lip K f) (hKL : K ≤ L) : Lip L f := by
  -- >>> GAP g7 (gate): prove it for every function.
  intro x y
  have h1 := h x y
  have hd : 0 ≤ |x - y| := abs_nonneg _
  nlinarith
  -- <<< GAP g7

/-- The bounds of two functions add up to a bound of their sum. -/
theorem lip_add (K L : ℝ) (f g : ℝ → ℝ) (hf : Lip K f) (hg : Lip L g) :
    Lip (K + L) (fun x => f x + g x) := by
  -- >>> GAP g8 (gate): prove it for every two functions.
  intro x y
  have h1 := hf x y
  have h2 := hg x y
  have e : f x + g x - (f y + g y) = (f x - f y) + (g x - g y) := by ring
  rw [e]
  calc |(f x - f y) + (g x - g y)| ≤ |f x - f y| + |g x - g y| := tri _ _
    _ ≤ K * |x - y| + L * |x - y| := by linarith
    _ = (K + L) * |x - y| := by ring
  -- <<< GAP g8

/-- The bounds of two functions multiply to a bound of their composite. -/
theorem lip_comp (K L : ℝ) (f g : ℝ → ℝ) (hf : Lip K f) (hg : Lip L g) :
    Lip (L * K) (fun x => g (f x)) := by
  -- >>> GAP g9 (gate): prove it for every two functions.
  have hL : 0 ≤ L := nonneg_of_lip L g hg 0 1 (by norm_num)
  intro x y
  calc |g (f x) - g (f y)| ≤ L * |f x - f y| := hg _ _
    _ ≤ L * (K * |x - y|) := mul_le_mul_of_nonneg_left (hf x y) hL
    _ = L * K * |x - y| := by ring
  -- <<< GAP g9

/-- A function with a slope bound is uniformly continuous: one `δ` serves every point. -/
theorem lip_uniform (K : ℝ) (f : ℝ → ℝ) (h : Lip K f) :
    ∀ ε > 0, ∃ δ > 0, ∀ x y : ℝ, |x - y| < δ → |f x - f y| < ε := by
  -- >>> GAP g10 (gate): choose δ from ε and K, then prove the bound.
  intro ε hε
  have hK : 0 ≤ |K| := abs_nonneg K
  refine ⟨ε / (|K| + 1), by positivity, ?_⟩
  intro x y hxy
  have h1 := h x y
  have hd : 0 ≤ |x - y| := abs_nonneg _
  have hKK : K ≤ |K| := le_abs_self K
  have h2 : (|K| + 1) * |x - y| < ε := by
    have h3 := (lt_div_iff₀ (by positivity : (0 : ℝ) < |K| + 1)).mp hxy
    linarith
  nlinarith
  -- <<< GAP g10

end SlopeBound
