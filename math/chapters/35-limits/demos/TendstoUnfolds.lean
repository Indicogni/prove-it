-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# TendstoUnfolds
What Mathlib's `Filter.Tendsto` is. Lesson 35-04 prints the definitions of `Filter.Tendsto` and
`Filter.atTop`, then asks what `intro ε hε` does to a goal `Tendsto a atTop (nhds L)`: the same
two words that open every proof about `TendsTo`. What are `ε` and `hε` here?
-/
namespace TendstoUnfolds

/--
info: @Filter.Tendsto : {α : Type u_1} → {β : Type u_2} → (α → β) → Filter α → Filter β → Prop
-/
#guard_msgs in
#check @Filter.Tendsto

/-- `Tendsto f l₁ l₂` is, by definition, an inequality between two filters: the image of `l₁`
under `f` is below `l₂`. Lean accepts `Iff.rfl`, so the two sides are the same statement. -/
theorem tendsto_is_le (a : ℕ → ℝ) (L : ℝ) :
    Filter.Tendsto a Filter.atTop (nhds L) ↔ Filter.map a Filter.atTop ≤ nhds L := Iff.rfl

/-- `≤` between filters is, by definition, "every set in the right-hand filter is in the
left-hand one". -/
theorem filter_le_is_sets (f g : Filter ℝ) : f ≤ g ↔ ∀ s ∈ g, s ∈ f := Iff.rfl

open Filter

/-- info: Tendsto (fun n => 1 / (↑n + 1)) atTop (nhds 0) : Prop -/
#guard_msgs in
#check Tendsto (fun n : ℕ => 1 / ((n : ℝ) + 1)) atTop (nhds 0)

/-- info: ∀ᶠ (n : ℕ) in atTop, n ≥ 5 : Prop -/
#guard_msgs in
#check ∀ᶠ n in atTop, (n : ℕ) ≥ 5

theorem intro_on_tendsto (a : ℕ → ℝ) (L : ℝ) : Tendsto a atTop (nhds L) := by
  intro ε hε -- @at s1
  sorry

end TendstoUnfolds
