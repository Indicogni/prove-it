-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NegatedArrow
A rule `p → q` fails when its condition holds and its conclusion does not: `p ∧ ¬ q`. Here are
both directions between `¬ (p → q)` and `p ∧ ¬ q`, each with the axiom list `#print axioms`
reports. Which direction needs a classical axiom?
-/
namespace NegatedArrow

/-- A condition that holds and a conclusion that fails refute the rule. -/
theorem not_imp_of_and_not {p q : Prop} (h : p ∧ ¬ q) : ¬ (p → q) := by
  intro hpq
  obtain ⟨hp, hnq⟩ := h
  exact hnq (hpq hp)

/-- A refuted rule gives a condition that holds and a conclusion that fails. -/
theorem and_not_of_not_imp {p q : Prop} (h : ¬ (p → q)) : p ∧ ¬ q := by
  constructor
  · apply Classical.byContradiction
    intro hnp
    exact h (fun hp => absurd hp hnp)
  · intro hq
    exact h (fun _ => hq)

/-- info: 'NegatedArrow.not_imp_of_and_not' does not depend on any axioms -/
#guard_msgs in
#print axioms not_imp_of_and_not

/-- info: 'NegatedArrow.and_not_of_not_imp' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms and_not_of_not_imp

end NegatedArrow
