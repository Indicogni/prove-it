-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClassicalMovesAxioms
Lesson 05-06: the four theorems of `examples/ClassicalMoves.lean`, copied with the same proofs,
and the axiom list of each, pinned with `#guard_msgs`. Files do not import each other, so the
copy is what the pins check; the lesson shows these lists only after you have predicted them.
-/
namespace ClassicalMovesAxioms

/-- Proof by cases on `p`: if `q` follows from `p` and also from `¬p`, then `q` holds. -/
theorem cases_on_p (p q : Prop) (hpq : p → q) (hnpq : ¬p → q) : q := by
  by_cases hp : p
  · exact hpq hp
  · exact hnpq hp

/-- Proof by contradiction: to prove `p`, assume `¬p` and reach `False`. -/
theorem not_not_elim (p : Prop) (h : ¬¬p) : p := by
  apply Classical.byContradiction
  intro hnp
  exact h hnp

/-- Modus tollens: from `p → q` and `¬q`, conclude `¬p`. -/
theorem modus_tollens (p q : Prop) (hpq : p → q) (hnq : ¬q) : ¬p := by
  intro hp
  exact hnq (hpq hp)

/-- Proof by contraposition: to prove `p → q`, it is enough to have `¬q → ¬p`. -/
theorem of_contrapositive (p q : Prop) (h : ¬q → ¬p) : p → q := by
  intro hp
  apply Classical.byContradiction
  intro hnq
  exact h hnq hp

/-- info: 'ClassicalMovesAxioms.cases_on_p' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms cases_on_p

/-- info: 'ClassicalMovesAxioms.not_not_elim' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms not_not_elim

/-- info: 'ClassicalMovesAxioms.modus_tollens' does not depend on any axioms -/
#guard_msgs in
#print axioms modus_tollens

/--
info: 'ClassicalMovesAxioms.of_contrapositive' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms of_contrapositive

end ClassicalMovesAxioms
