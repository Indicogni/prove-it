-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# WhereTheCastGoes
Lesson 35-01's numerals and casts. The same characters `1 / (n + 1)` with `n : ℕ` describe two
different sequences, depending on where Lean puts the cast `↑` from `ℕ` to `ℝ`. Which one is
the reciprocal sequence?
-/
namespace WhereTheCastGoes

def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- info: fun n => 1 / (↑n + 1) : ℕ → ℝ -/
#guard_msgs in
#check fun n : ℕ => (1 / (n + 1) : ℝ)

/-- info: fun n => ↑(1 / (n + 1)) : ℕ → ℝ -/
#guard_msgs in
#check fun n : ℕ => ((1 / (n + 1) : ℕ) : ℝ)

/-- info: [1, 0, 0, 0, 0, 0] -/
#guard_msgs in
#eval (List.range 6).map (fun n : ℕ => 1 / (n + 1))

/-- info: [1, 1 / 2, 1 / 3, 1 / 4, 1 / 5, 1 / 6] -/
#guard_msgs in
#eval (List.range 6).map (fun n : ℕ => (1 : ℚ) / (n + 1))

/-- Division in `ℕ` first, then the cast: the sequence `1, 0, 0, …`. It tends to 0. -/
theorem floored_tendsTo_zero : TendsTo (fun n : ℕ => ((1 / (n + 1) : ℕ) : ℝ)) 0 := by
  intro ε hε
  use 1
  intro n hn
  have h : 1 / (n + 1) = 0 := Nat.div_eq_of_lt (by omega)
  simp only [h, Nat.cast_zero, sub_zero, abs_zero]
  exact hε

end WhereTheCastGoes
