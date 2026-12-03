-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Topology.MetricSpace.Pseudo.Defs
import Mathlib.Tactic.Linarith
/-!
# BoundedMonotone
Blueprint capstone, option (b): a sequence of real numbers that never goes down and stays below
some bound converges, and its limit is the least upper bound of its terms. The result is stated
twice, with the chapter's own `TendsTo` and with Mathlib's `Filter.Tendsto`. Below the result,
five short theorems test the statements: what goes wrong if a hypothesis is dropped or turned
around, if the limit is any bound instead of the least one, or if the terms have no bound at all.
The blueprint is yours: its nodes go in the `helpers` region, and `BRIEF.md` fixes three of them.
Mathlib's monotone convergence theorems are not imported: the argument is yours.
-/
namespace BoundedMonotone

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L` (lesson 35-01). -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

-- >>> GAP helpers (capstone): your blueprint. State and prove its nodes: nodes 1, 2 and 4 under the names and in the form BRIEF.md gives, and the others as you plan them.
-- <<< GAP helpers

/-! ## The result -/

/-- A sequence that never goes down and is bounded above tends to the least upper bound of its
terms. -/
theorem tendsTo_sSup (a : ℕ → ℝ) (hmono : Monotone a) (hbdd : BddAbove (Set.range a)) :
    TendsTo a (sSup (Set.range a)) := by
  -- >>> GAP g1 (capstone): the main theorem of your blueprint; cite your nodes.
  sorry -- GAP
  -- <<< GAP g1

/-- The same result in Mathlib's language. -/
theorem tendsto_sSup (a : ℕ → ℝ) (hmono : Monotone a) (hbdd : BddAbove (Set.range a)) :
    Filter.Tendsto a Filter.atTop (nhds (sSup (Set.range a))) := by
  -- >>> GAP g2 (capstone): from the main theorem, across the bridge.
  sorry -- GAP
  -- <<< GAP g2

/-! ## Why the statements say what they should -/

/-- Drop `Monotone a` and a bounded sequence need not converge. -/
theorem without_monotone : ¬ ∀ a : ℕ → ℝ, BddAbove (Set.range a) → ∃ L, TendsTo a L := by
  -- >>> GAP g3 (capstone): a bounded sequence that never settles.
  sorry -- GAP
  -- <<< GAP g3

/-- Drop the bound and a sequence that never goes down need not converge. -/
theorem without_bound : ¬ ∀ a : ℕ → ℝ, Monotone a → ∃ L, TendsTo a L := by
  -- >>> GAP g4 (capstone): a sequence that never goes down and has no bound.
  sorry -- GAP
  -- <<< GAP g4

/-- The bound has to be on the side the sequence moves to: a sequence that never goes up and is
bounded above need not converge. -/
theorem bound_on_wrong_side :
    ¬ ∀ a : ℕ → ℝ, Antitone a → BddAbove (Set.range a) → ∃ L, TendsTo a L := by
  -- >>> GAP g5 (capstone): a sequence that never goes up, bounded above, with no limit.
  sorry -- GAP
  -- <<< GAP g5

/-- The limit is the least upper bound, not any upper bound. -/
theorem not_every_bound :
    ¬ ∀ a : ℕ → ℝ, Monotone a → ∀ b ∈ upperBounds (Set.range a), TendsTo a b := by
  -- >>> GAP g6 (capstone): one sequence and one bound of it that is not its limit.
  sorry -- GAP
  -- <<< GAP g6

/-- Without the bound, `sSup` still names a number, Mathlib's junk value 0: dropped from the main
theorem, `hbdd` would leave a claim that counting tends to 0. -/
theorem junk_value : sSup (Set.range (fun n : ℕ => (n : ℝ))) = 0 := by
  -- >>> GAP g7 (capstone): the library fact about `sSup` of a set with no upper bound.
  sorry -- GAP
  -- <<< GAP g7

end BoundedMonotone
