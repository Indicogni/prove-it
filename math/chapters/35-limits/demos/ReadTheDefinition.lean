-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# ReadTheDefinition
The paper definition of a limit, written in Lean and printed back by Lean. Lesson 35-00 reads it
symbol by symbol: which names are chosen by whom, and in which order. Nothing here is proved.
-/
namespace ReadTheDefinition

/-- `a` tends to `L`: for every tolerance `ε > 0` there is an index `N` such that every term
from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/--
info: def ReadTheDefinition.TendsTo : (ℕ → ℝ) → ℝ → Prop :=
fun a L => ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε
-/
#guard_msgs in
#print TendsTo

/-- A sequence of real numbers is a function from `ℕ` to `ℝ`: one real number for each index. -/
noncomputable def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

/-- info: ReadTheDefinition.recip (n : ℕ) : ℝ -/
#guard_msgs in
#check recip

/-- info: TendsTo recip 0 : Prop -/
#guard_msgs in
#check TendsTo recip 0

end ReadTheDefinition
