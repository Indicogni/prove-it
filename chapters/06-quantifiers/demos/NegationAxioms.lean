-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NegationAxioms
Four ways to move a negation across a quantifier, each proved once, and the axiom list
`#print axioms` reports for each. Which of the four need a classical axiom?
-/
namespace NegationAxioms

/-- One counterexample refutes "for all". -/
theorem not_forall_of_exists_not {α : Type} {P : α → Prop} (h : ∃ x, ¬ P x) : ¬ ∀ x, P x := by
  intro hall
  obtain ⟨x, hx⟩ := h
  exact hx (hall x)

/-- "Not for all" gives a counterexample, through the library's classical lemma. -/
theorem exists_not_of_not_forall {α : Type} {P : α → Prop} (h : ¬ ∀ x, P x) : ∃ x, ¬ P x :=
  Classical.not_forall.mp h

/-- "There is none" means "each one fails". -/
theorem forall_not_of_not_exists {α : Type} {P : α → Prop} (h : ¬ ∃ x, P x) : ∀ x, ¬ P x := by
  intro x hx
  exact h ⟨x, hx⟩

/-- "Each one fails" means "there is none". -/
theorem not_exists_of_forall_not {α : Type} {P : α → Prop} (h : ∀ x, ¬ P x) : ¬ ∃ x, P x := by
  intro hex
  obtain ⟨x, hx⟩ := hex
  exact h x hx

/-- info: 'NegationAxioms.not_forall_of_exists_not' does not depend on any axioms -/
#guard_msgs in
#print axioms not_forall_of_exists_not

/-- info: 'NegationAxioms.exists_not_of_not_forall' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms exists_not_of_not_forall

/-- info: 'NegationAxioms.forall_not_of_not_exists' does not depend on any axioms -/
#guard_msgs in
#print axioms forall_not_of_not_exists

/-- info: 'NegationAxioms.not_exists_of_forall_not' does not depend on any axioms -/
#guard_msgs in
#print axioms not_exists_of_forall_not

/-- info: 'Classical.not_forall' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Classical.not_forall

/-- info: 'not_exists' does not depend on any axioms -/
#guard_msgs in
#print axioms not_exists

end NegationAxioms
