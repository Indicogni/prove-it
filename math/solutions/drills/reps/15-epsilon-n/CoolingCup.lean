-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
/-!
# CoolingCup
Rep 15: the ε–N template. A cup of tea cools toward the room's 20 degrees: `n` minutes after it is
poured it is `20 + 5 / (n + 1)` degrees. Prove from the definition that its temperature tends to 20.
-/
namespace CoolingCup

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N : ℕ, ∀ n ≥ N, |a n - L| < ε

/-- The tea's temperature `n` minutes after it is poured. -/
noncomputable def temp (n : ℕ) : ℝ := 20 + 5 / ((n : ℝ) + 1)

/-- The tea cools toward 20 degrees. -/
theorem cools_to_room : TendsTo temp 20 := by
  -- >>> GAP g1 (rep): take ε, choose N from ε, take n, then bound the distance.
  intro ε hε
  obtain ⟨N, hN⟩ := exists_nat_gt (5 / ε)
  refine ⟨N, ?_⟩
  intro n hn
  have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn
  have hpos : (0 : ℝ) < (n : ℝ) + 1 := by positivity
  rw [temp, add_sub_cancel_left, abs_of_pos (by positivity), div_lt_iff₀ hpos]
  rw [div_lt_iff₀ hε] at hN
  nlinarith
  -- <<< GAP g1

end CoolingCup
