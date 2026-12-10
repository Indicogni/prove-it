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
  sorry -- GAP
-- <<< GAP s1

/-- The line through (0, 1) with slope 3. -/
def line (x : ℝ) : ℝ := 3 * x + 1

/-- The square function. -/
def square (x : ℝ) : ℝ := x ^ 2

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

/-- Every affine function `a * x + b` has slope at most `|a|`. -/
theorem lip_affine (a b : ℝ) : Lip |a| (fun x => a * x + b) := by
  -- >>> GAP g1 (gate): prove it from your definition, for every a and b.
  sorry -- GAP
  -- <<< GAP g1

/-- The absolute value has slope at most 1. -/
theorem lip_abs : Lip 1 (fun x => |x|) := by
  -- >>> GAP g2 (gate): prove it from your definition.
  sorry -- GAP
  -- <<< GAP g2

/-- `line` has slope at most 3. -/
theorem lip_line : Lip 3 line := by
  -- >>> GAP g3 (gate): prove it from your definition.
  sorry -- GAP
  -- <<< GAP g3

/-- `line` does not have slope at most 2. -/
theorem not_lip_line_two : ¬ Lip 2 line := by
  -- >>> GAP g4 (gate): refute it from your definition.
  sorry -- GAP
  -- <<< GAP g4

/-- The absolute value does not have slope at most `1 / 2`. -/
theorem not_lip_abs_half : ¬ Lip (1 / 2) (fun x => |x|) := by
  -- >>> GAP g11 (gate): refute it from your definition.
  sorry -- GAP
  -- <<< GAP g11

/-- The square function has no slope bound at all. -/
theorem not_lip_square (K : ℝ) : ¬ Lip K square := by
  -- >>> GAP g5 (gate): refute it from your definition, for every K.
  sorry -- GAP
  -- <<< GAP g5

/-- A slope bound of a function that takes two different inputs is never negative. -/
theorem nonneg_of_lip (K : ℝ) (f : ℝ → ℝ) (h : Lip K f) (x y : ℝ) (hxy : x ≠ y) : 0 ≤ K := by
  -- >>> GAP g6 (gate): prove it for every function.
  sorry -- GAP
  -- <<< GAP g6

/-- A larger number is a slope bound too. -/
theorem lip_mono (K L : ℝ) (f : ℝ → ℝ) (h : Lip K f) (hKL : K ≤ L) : Lip L f := by
  -- >>> GAP g7 (gate): prove it for every function.
  sorry -- GAP
  -- <<< GAP g7

/-- The bounds of two functions add up to a bound of their sum. -/
theorem lip_add (K L : ℝ) (f g : ℝ → ℝ) (hf : Lip K f) (hg : Lip L g) :
    Lip (K + L) (fun x => f x + g x) := by
  -- >>> GAP g8 (gate): prove it for every two functions.
  sorry -- GAP
  -- <<< GAP g8

/-- The bounds of two functions multiply to a bound of their composite. -/
theorem lip_comp (K L : ℝ) (f g : ℝ → ℝ) (hf : Lip K f) (hg : Lip L g) :
    Lip (L * K) (fun x => g (f x)) := by
  -- >>> GAP g9 (gate): prove it for every two functions.
  sorry -- GAP
  -- <<< GAP g9

/-- A function with a slope bound is uniformly continuous: one `δ` serves every point. -/
theorem lip_uniform (K : ℝ) (f : ℝ → ℝ) (h : Lip K f) :
    ∀ ε > 0, ∃ δ > 0, ∀ x y : ℝ, |x - y| < δ → |f x - f y| < ε := by
  -- >>> GAP g10 (gate): choose δ from ε and K, then prove the bound.
  sorry -- GAP
  -- <<< GAP g10

end SlopeBound
