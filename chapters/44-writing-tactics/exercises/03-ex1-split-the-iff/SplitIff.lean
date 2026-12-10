-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# SplitIff
Warm-up for lesson 44-03: a tactic `split_iff` that replaces a goal `a ↔ b` by two goals, `a → b`
named `mp` and `b → a` named `mpr`. Can you write it in the shape of `split_and`?
-/
namespace SplitIff
open Lean Meta Elab Tactic

-- >>> GAP s1 (warm-up): the tactic `split_iff`, in the shape of `split_and` from examples/SplitAndHyp.lean.
-- GAP
-- <<< GAP s1

/-- Every proposition is equivalent to itself. -/
theorem iff_self' (p : Prop) : p ↔ p := by
  -- >>> GAP g1 (warm-up): your tactic, then close `mp` and `mpr`.
  sorry -- GAP
  -- <<< GAP g1

/-- The two sides of a conjunction can swap. -/
theorem and_comm_iff (p q : Prop) : p ∧ q ↔ q ∧ p := by
  -- >>> GAP g2 (warm-up): your tactic, then close `mp` and `mpr`.
  sorry -- GAP
  -- <<< GAP g2

end SplitIff
