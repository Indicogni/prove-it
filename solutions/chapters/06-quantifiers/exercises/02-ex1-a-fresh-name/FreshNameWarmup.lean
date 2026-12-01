-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FreshNameWarmup
Warm-up for lesson 06-02. Each statement has a parameter before the colon and a number bound by
`∀` after it. They are different numbers. Read which one each name means. The first faded theorem
grades that reading; the second is practice in choosing names a reader can follow.
-/
namespace FreshNameWarmup

/-- Worked: `intro m` gives the bound number a fresh name, so no name in the state is hidden. -/
theorem le_ten_and_refl (n : Nat) (hn : n ≤ 10) : n ≤ 10 ∧ ∀ n : Nat, n ≤ n := by
  constructor
  · exact hn
  · intro m
    exact Nat.le_refl m

/-- Faded: the supplied `intro k` reuses the parameter's name. Read the state before you write:
which `k` is the parameter now, and which one is the bound number? The parameter's new label
cannot be typed. -/
theorem refl_and_succ (k : Nat) : ∀ j : Nat, k ≤ k ∧ j < j + 1 := by
  intro k
  -- >>> GAP g1 (warm-up): prove both halves; the first is about the parameter.
  exact ⟨Nat.le_refl _, Nat.lt_add_one k⟩
  -- <<< GAP g1

/-- Faded: you write the `intro` this time. Pick a name that keeps both numbers typeable. The
grader does not check the name, because Lean can fill both numbers from the goal: this one is
practice in naming for whoever reads the proof. -/
theorem succ_and_refl (k : Nat) : ∀ j : Nat, k < k + 1 ∧ j ≤ j := by
  -- >>> GAP g2 (warm-up): introduce the bound number under a fresh name, then prove both halves.
  intro j
  exact ⟨Nat.lt_add_one k, Nat.le_refl j⟩
  -- <<< GAP g2

/-- Witness: the worked theorem at one number, with one `decide` for its hypothesis. -/
theorem le_ten_and_refl_witness : 7 ≤ 10 ∧ ∀ n : Nat, n ≤ n :=
  le_ten_and_refl 7 (by decide)

end FreshNameWarmup
