-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# Glue
Stretch for lesson 44-03: one tactic, `glue`, for goals built from `∧` and `→`. It introduces
arrows, splits conjunctions, and closes each leaf with a hypothesis or a part of one. Which true
statements built from `∧` and `→` are out of its reach?
-/
namespace Glue
open Lean Meta Elab Tactic

/-- A conjunction behind a name: `Both p q` unfolds to `p ∧ q`. -/
def Both (p q : Prop) : Prop := p ∧ q

-- >>> GAP s1 (stretch): the tactic `glue`, declared with `syntax` and `elab_rules`, and the functions it needs.
syntax "glue" : tactic

elab_rules : tactic
  | `(tactic| glue) => do
    let gs ← Lean.Elab.Tactic.evalTacticAt (← `(tactic| (intros; simp_all [Both]))) (← getMainGoal)
    setGoals gs
-- <<< GAP s1

/-- The chapter's opening statement. -/
theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  -- >>> GAP g1 (stretch): your tactic, once.
  glue
  -- <<< GAP g1

/-- Regrouping a conjunction of three. -/
theorem and_assoc' (p q r : Prop) : (p ∧ q) ∧ r → p ∧ (q ∧ r) := by
  -- >>> GAP g2 (stretch): your tactic, once.
  glue
  -- <<< GAP g2

/-- Arrows and conjunctions mixed, with a conjunction behind `Both`. -/
theorem curry_both (p q r : Prop) : Both p q → r → (r ∧ q) ∧ p := by
  -- >>> GAP g3 (stretch): your tactic, once.
  glue
  -- <<< GAP g3

end Glue
