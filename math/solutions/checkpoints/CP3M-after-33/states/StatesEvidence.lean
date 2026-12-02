-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
/-!
# StatesEvidence
Maintainer evidence for the two `EXPLAIN.md` files and the task READMEs (not a learner file). The
goals themselves are read with `./prove goals` on the attempts; each other claim is a declaration
here. Checked by `./prove check` with `StatesEvidence.check.toml` (`expect = "pass"`).
-/
namespace StatesEvidence

/-! ## Task 1 -/

noncomputable def mean (total count : ℕ) : ℝ := total / count

/-- README: 7 points in 2 games average 3.5, not 3. -/
example : mean 7 2 = 3.5 := by
  unfold mean
  norm_num

/-- EXPLAIN, reason B: at `count = 0` the average is the junk value 0. -/
example (total : ℕ) : mean total 0 = 0 := by
  unfold mean
  simp

/-- EXPLAIN, reason C: with `h` carried across, `linarith` closes the very goal the attempt left. -/
example (total count : ℕ) (h : count ≤ total) (_hc' : (0 : ℝ) < count) :
    1 * (count : ℝ) ≤ total := by
  have h' : (count : ℝ) ≤ total := by exact_mod_cast h
  linarith

/-- EXPLAIN: without the cast of `h`, the same `linarith` fails on that goal. -/
example (total count : ℕ) (h : count ≤ total) (_hc' : (0 : ℝ) < count) :
    1 * (count : ℝ) ≤ total := by
  fail_if_success linarith
  exact_mod_cast (by omega : 1 * count ≤ total)

/-! ## Task 2 -/

/-- EXPLAIN: the goal `2 ∣ n` holds at 0 and fails at 1, where the claim itself holds. -/
example : 2 ∣ 0 ∧ ¬ 2 ∣ 1 ∧ 2 ∣ 1 * (1 + 1) := by decide

/-- EXPLAIN: the lemma's hypothesis is enough but not needed: at `n = 1` the other factor is even. -/
example : ¬ 2 ∣ 1 ∧ 2 ∣ (1 + 1) := by decide

/-- EXPLAIN: line 15 rewrites with an `iff`. -/
example (n : ℕ) : 2 ∣ n ↔ n % 2 = 0 := Nat.dvd_iff_mod_eq_zero

end StatesEvidence
