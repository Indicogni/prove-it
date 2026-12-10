-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
/-!
# SteadySteps
Mastery drill D2, math variant, twin. A sequence of integers *moves in steps of at most `K`* when
no two consecutive terms are further apart than `K`; the README says it precisely. Write that
definition as `Steady`, then prove the theorems below it: sequences that have such a bound,
sequences that have none, three rules for building new bounds from old ones, and the consequence
that matters: after `n` steps a steady sequence has moved at most `K * n`.
-/
namespace SteadySteps

/-- `Steady K a`: the sequence `a` moves in steps of at most `K`, in the sense of the README. -/
-- >>> GAP s1 (gate): write the definition from the README's prose.
def Steady (K : ℤ) (a : ℕ → ℤ) : Prop :=
  ∀ n : ℕ, |a (n + 1) - a n| ≤ K
-- <<< GAP s1

/-- The sequence 1, 4, 7, 10, …: three times `n`, plus 1. -/
def ramp (n : ℕ) : ℤ := 3 * n + 1

/-- The sequence 1, -1, 1, -1, … -/
def flip (n : ℕ) : ℤ := (-1) ^ n

/-- The squares 0, 1, 4, 9, … -/
def squares (n : ℕ) : ℤ := (n : ℤ) ^ 2

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
axiom tri (x y : ℤ) : |x + y| ≤ |x| + |y|
-- <<< GAP helpers

/-- Every sequence `c * n + d` moves in steps of at most `|c|`. -/
theorem steady_affine (c d : ℤ) : Steady |c| (fun n => c * n + d) := by
  -- >>> GAP g1 (gate): prove it from your definition, for every c and d.
  intro n
  have e : c * ((n + 1 : ℕ) : ℤ) + d - (c * (n : ℤ) + d) = c := by push_cast; ring
  rw [e]
  -- <<< GAP g1

/-- `flip` moves in steps of at most 2. -/
theorem steady_flip : Steady 2 flip := by
  -- >>> GAP g2 (gate): prove it from your definition.
  intro n
  have e : flip (n + 1) - flip n = -2 * (-1) ^ n := by simp only [flip, pow_succ]; ring
  rw [e, abs_mul, abs_pow]
  norm_num
  -- <<< GAP g2

/-- `ramp` moves in steps of at most 3. -/
theorem steady_ramp : Steady 3 ramp := by
  -- >>> GAP g3 (gate): prove it from your definition.
  have h := steady_affine 3 1
  rw [abs_of_pos (show (0 : ℤ) < 3 by norm_num)] at h
  exact h
  -- <<< GAP g3

/-- `ramp` does not move in steps of at most 2. -/
theorem not_steady_ramp_two : ¬ Steady 2 ramp := by
  -- >>> GAP g4 (gate): refute it from your definition.
  intro h
  have h1 := h 0
  norm_num [ramp] at h1
  -- <<< GAP g4

/-- `flip` does not move in steps of at most 1. -/
theorem not_steady_flip_one : ¬ Steady 1 flip := by
  -- >>> GAP g11 (gate): refute it from your definition.
  intro h
  have h1 := h 0
  norm_num [flip] at h1
  -- <<< GAP g11

/-- The squares have no step bound at all. -/
theorem not_steady_squares (K : ℤ) : ¬ Steady K squares := by
  -- >>> GAP g5 (gate): refute it from your definition, for every K.
  intro h
  have h1 := h K.toNat
  have hK : K ≤ (K.toNat : ℤ) := Int.self_le_toNat K
  have e : squares (K.toNat + 1) - squares K.toNat = 2 * (K.toNat : ℤ) + 1 := by
    simp only [squares]; push_cast; ring
  rw [e, abs_of_nonneg (by positivity)] at h1
  linarith
  -- <<< GAP g5

/-- A step bound is never negative. -/
theorem nonneg_of_steady (K : ℤ) (a : ℕ → ℤ) (h : Steady K a) : 0 ≤ K := by
  -- >>> GAP g6 (gate): prove it for every sequence.
  exact le_trans (abs_nonneg _) (h 0)
  -- <<< GAP g6

/-- A larger number is a step bound too. -/
theorem steady_mono (K L : ℤ) (a : ℕ → ℤ) (h : Steady K a) (hKL : K ≤ L) : Steady L a := by
  -- >>> GAP g7 (gate): prove it for every sequence.
  intro n
  exact le_trans (h n) hKL
  -- <<< GAP g7

/-- The bounds of two sequences add up to a bound of their sum. -/
theorem steady_add (K L : ℤ) (a b : ℕ → ℤ) (ha : Steady K a) (hb : Steady L b) :
    Steady (K + L) (fun n => a n + b n) := by
  -- >>> GAP g8 (gate): prove it for every two sequences.
  intro n
  have e : a (n + 1) + b (n + 1) - (a n + b n) = (a (n + 1) - a n) + (b (n + 1) - b n) := by ring
  rw [e]
  calc |(a (n + 1) - a n) + (b (n + 1) - b n)| ≤ |a (n + 1) - a n| + |b (n + 1) - b n| :=
        tri _ _
    _ ≤ K + L := add_le_add (ha n) (hb n)
  -- <<< GAP g8

/-- Starting later keeps the bound: the sequence from term `k` on moves in steps of at most `K`. -/
theorem steady_shift (K : ℤ) (a : ℕ → ℤ) (h : Steady K a) (k : ℕ) : Steady K (fun n => a (n + k)) := by
  -- >>> GAP g9 (gate): prove it for every sequence and every k.
  intro n
  have e : n + 1 + k = (n + k) + 1 := by omega
  simp only [e]
  exact h (n + k)
  -- <<< GAP g9

/-- After `n` steps from term `m`, a steady sequence has moved at most `K * n`. -/
theorem steady_far (K : ℤ) (a : ℕ → ℤ) (h : Steady K a) (m n : ℕ) :
    |a (m + n) - a m| ≤ K * n := by
  -- >>> GAP g10 (gate): prove it for every m and n.
  induction n with
  | zero => simp
  | succ n ih =>
    have e : a (m + (n + 1)) - a m = (a (m + n + 1) - a (m + n)) + (a (m + n) - a m) := by
      rw [← Nat.add_assoc]; ring
    rw [e]
    calc |(a (m + n + 1) - a (m + n)) + (a (m + n) - a m)|
        ≤ |a (m + n + 1) - a (m + n)| + |a (m + n) - a m| := abs_add_le _ _
      _ ≤ K + K * n := add_le_add (h (m + n)) ih
      _ = K * ((n + 1 : ℕ) : ℤ) := by push_cast; ring
  -- <<< GAP g10

/-- One window serves every starting term: for every tolerance `ε`, there is a number of steps `δ`
such that, from any term `m`, the terms fewer than `δ` steps on stay within `ε` of `a m`. -/
theorem steady_uniform (K : ℤ) (a : ℕ → ℤ) (h : Steady K a) :
    ∀ ε ≥ (0 : ℤ), ∃ δ : ℕ, 0 < δ ∧ ∀ m d : ℕ, d < δ → |a (m + d) - a m| ≤ ε := by
  -- >>> GAP g12 (gate): choose δ from ε and K, then prove the bound.
  intro ε hε
  refine ⟨(ε / (|K| + 1)).toNat + 1, by omega, ?_⟩
  intro m d hd
  have hK : 0 ≤ |K| := abs_nonneg K
  have hKK : K ≤ |K| := le_abs_self K
  have hq : 0 ≤ ε / (|K| + 1) := Int.ediv_nonneg hε (by positivity)
  have hd' : (d : ℤ) ≤ ε / (|K| + 1) := by omega
  have h2 : (d : ℤ) * (|K| + 1) ≤ ε := (Int.le_ediv_iff_mul_le (by positivity)).mp hd'
  have hfar := steady_far K a h m d
  have hd0 : (0 : ℤ) ≤ d := by positivity
  nlinarith
  -- <<< GAP g12

end SteadySteps
