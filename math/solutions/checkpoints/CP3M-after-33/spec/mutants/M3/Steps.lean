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
  (∀ n, d ∣ a n) ∧ ∀ e, (∀ n, e ∣ a n) → e ≤ max d d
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
/-- Every term of `cubic` is a multiple of 3. -/
theorem three_dvd_cubic (n : ℕ) : 3 ∣ cubic n := by
  unfold cubic
  rw [Nat.dvd_iff_mod_eq_zero]
  have h : n % 3 < 3 := Nat.mod_lt n (by norm_num)
  have hp := Nat.pow_mod n 3 3
  interval_cases hr : n % 3 <;> omega
-- <<< GAP helpers

/-- Every term of `cubic` is a multiple of 3, and no larger number divides every term. -/
theorem step_cubic : StepOf cubic 3 := by
  -- >>> GAP g1 (gate): prove it from your definition.
  refine ⟨fun n => three_dvd_cubic n, ?_⟩
  intro e he
  have h1 := he 1
  have h3 : cubic 1 = 3 := by decide
  rw [h3] at h1
  exact le_max_of_le_left (Nat.le_of_dvd (by norm_num) h1)
  -- <<< GAP g1

/-- The step of `evens` is 2. -/
theorem step_evens : StepOf evens 2 := by
  -- >>> GAP g2 (gate): prove it from your definition.
  refine ⟨fun n => ⟨2 * n + 3, by unfold evens; omega⟩, ?_⟩
  intro e he
  have h0 := he 0
  have h1 := he 1
  unfold evens at h0 h1
  have h6 : e ≤ 6 := Nat.le_of_dvd (by norm_num) h0
  refine le_max_of_le_left ?_
  interval_cases e <;> omega
  -- <<< GAP g2

/-- The step of the natural numbers is 1. -/
theorem step_naturals : StepOf naturals 1 := by
  -- >>> GAP g3 (gate): prove it from your definition.
  refine ⟨fun n => ⟨naturals n, by omega⟩, ?_⟩
  intro e he
  exact le_max_of_le_left (Nat.le_of_dvd (by norm_num) (he 1))
  -- <<< GAP g3

/-- The step of `pairs` is 2. -/
theorem step_pairs : StepOf pairs 2 := by
  -- >>> GAP g4 (gate): prove it from your definition.
  refine ⟨fun n => ⟨2 * (n / 2) + 3, by unfold pairs; omega⟩, ?_⟩
  intro e he
  have h0 := he 0
  have h2 := he 2
  unfold pairs at h0 h2
  have h6 : e ≤ 6 := Nat.le_of_dvd (by norm_num) h0
  interval_cases e <;> omega
  -- <<< GAP g4

/-- For every `c` above 0, the step of the multiples of `c` is `c`. -/
theorem step_scaled (c : ℕ) (hc : 0 < c) : StepOf (scaled c) c := by
  -- >>> GAP g5 (gate): prove it from your definition, for every c above 0.
  refine ⟨fun n => ⟨n + 1, rfl⟩, ?_⟩
  intro e he
  have h0 := he 0
  have hs : scaled c 0 = c := by unfold scaled; omega
  rw [hs] at h0
  exact le_max_of_le_left (Nat.le_of_dvd hc h0)
  -- <<< GAP g5

/-- 1 is not the step of `cubic`. -/
theorem not_step_cubic_one : ¬ StepOf cubic 1 := by
  -- >>> GAP g6 (gate): refute it from your definition.
  intro h
  have h3 := h.2 3 (fun n => three_dvd_cubic n)
  simp at h3
  -- <<< GAP g6

/-- 6 is not the step of `cubic`. -/
theorem not_step_cubic_six : ¬ StepOf cubic 6 := by
  -- >>> GAP g7 (gate): refute it from your definition.
  intro h
  have h1 := h.1 1
  have h3 : cubic 1 = 3 := by decide
  rw [h3] at h1
  omega
  -- <<< GAP g7

/-- 4 is not the step of `evens`. -/
theorem not_step_evens_four : ¬ StepOf evens 4 := by
  -- >>> GAP g8 (gate): refute it from your definition.
  intro h
  have h0 := h.1 0
  unfold evens at h0
  omega
  -- <<< GAP g8

/-- No number is the step of `zeros`. -/
theorem not_step_zeros (d : ℕ) : ¬ StepOf zeros d := by
  -- >>> GAP g9 (gate): refute it from your definition, for every d.
  intro h
  have h1 := h.2 (d + 1) (fun n => ⟨0, rfl⟩)
  omega
  -- <<< GAP g9

/-- For every `c` above 0, `c` is not the step of the multiples of `2 * c`. -/
theorem not_step_doubled (c : ℕ) (hc : 0 < c) : ¬ StepOf (scaled (2 * c)) c := by
  -- >>> GAP g10 (gate): refute it from your definition, for every c above 0.
  intro h
  have h2 := h.2 (2 * c) (fun n => ⟨n + 1, rfl⟩)
  simp at h2
  omega
  -- <<< GAP g10

/-- A sequence has at most one step. -/
theorem step_unique (a : ℕ → ℕ) (d e : ℕ) (hd : StepOf a d) (he : StepOf a e) : d = e := by
  -- >>> GAP g11 (gate): use your definition in hd and he.
  have h1 := he.2 d hd.1
  have h2 := hd.2 e he.1
  simp at h1 h2
  omega
  -- <<< GAP g11

/-- If `d` is above 0, divides every term, and is the first term, then `d` is the step. -/
theorem step_of_first (a : ℕ → ℕ) (d : ℕ) (h : ∀ n, d ∣ a n) (h0 : a 0 = d) (hd : 0 < d) :
    StepOf a d := by
  -- >>> GAP g12 (gate): prove it from your definition and the three hypotheses.
  refine ⟨h, ?_⟩
  intro e he
  have h1 := he 0
  rw [h0] at h1
  exact le_max_of_le_left (Nat.le_of_dvd hd h1)
  -- <<< GAP g12

/-- The step of a sequence divides the sum of any two of its terms. -/
theorem step_dvd_add (a : ℕ → ℕ) (d : ℕ) (h : StepOf a d) (m n : ℕ) : d ∣ a m + a n := by
  -- >>> GAP g13 (gate): use your definition in h.
  exact Nat.dvd_add (h.1 m) (h.1 n)
  -- <<< GAP g13

end Steps
