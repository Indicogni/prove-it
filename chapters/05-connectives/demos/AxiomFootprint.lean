-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AxiomFootprint
Lesson 05-06: what each kind of proof costs, read from `#print axioms` (each output pinned with
`#guard_msgs`). Two laws proved with the moves of 05-01 to 05-03 use no axiom: non-contradiction,
`¬(p ∧ ¬p)`, and the double negation of excluded middle, `¬¬(p ∨ ¬p)`. `Classical.em` is where
the classical axiom enters. Proof by contraposition, proved with `by_cases` on an arbitrary
proposition, depends on `Classical.choice`: `by_cases hq : q` behaves like `rcases` on `q ∨ ¬q`,
built from a decision procedure for `q` when one exists and otherwise from
`Classical.propDecidable`; the same proof about divisibility, where `by_cases`
uses the decision procedure for `3 ∣ n`, does not. Without the classical step, contraposition
reaches only `¬¬q`. No gate statement is proved here.
-/
namespace AxiomFootprint

/-- Non-contradiction: `p` and `¬p` never hold together. -/
theorem not_and_not_self (p : Prop) : ¬(p ∧ ¬p) := by
  intro h
  obtain ⟨hp, hnp⟩ := h
  exact hnp hp

/-- Excluded middle cannot be refuted: assuming `¬(p ∨ ¬p)` leads to `False`. -/
theorem not_not_em (p : Prop) : ¬¬(p ∨ ¬p) := by
  intro h
  apply h
  right
  intro hp
  exact h (Or.inl hp)

theorem excluded_middle (p : Prop) : p ∨ ¬p :=
  Classical.em p

/-- Proof by contraposition for arbitrary propositions: `by_cases` falls back on
`Classical.propDecidable`. -/
theorem of_contrapositive_by_cases (p q : Prop) (h : ¬q → ¬p) : p → q := by
  intro hp
  by_cases hq : q
  · exact hq
  · exact absurd hp (h hq)

/-- The same proof about divisibility: `by_cases` on `3 ∣ n` uses the decision procedure. -/
theorem dvd_of_contrapositive (n : Nat) (h : ¬ 3 ∣ n → ¬ 6 ∣ n) : 6 ∣ n → 3 ∣ n := by
  intro h6
  by_cases h3 : 3 ∣ n
  · exact h3
  · exact absurd h6 (h h3)

/-- Contraposition without a classical step: from `¬q → ¬p` and `p`, only `¬¬q` follows. -/
theorem not_not_of_contrapositive (p q : Prop) (h : ¬q → ¬p) : p → ¬¬q := by
  intro hp hnq
  exact h hnq hp

/-- info: 'AxiomFootprint.not_and_not_self' does not depend on any axioms -/
#guard_msgs in
#print axioms not_and_not_self

/-- info: 'AxiomFootprint.not_not_em' does not depend on any axioms -/
#guard_msgs in
#print axioms not_not_em

/-- info: 'AxiomFootprint.excluded_middle' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms excluded_middle

/--
info: 'AxiomFootprint.of_contrapositive_by_cases' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms of_contrapositive_by_cases

/-- info: 'AxiomFootprint.dvd_of_contrapositive' depends on axioms: [propext] -/
#guard_msgs in
#print axioms dvd_of_contrapositive

/-- info: 'AxiomFootprint.not_not_of_contrapositive' does not depend on any axioms -/
#guard_msgs in
#print axioms not_not_of_contrapositive

end AxiomFootprint
