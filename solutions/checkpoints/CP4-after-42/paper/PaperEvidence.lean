-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PaperEvidence
Maintainer evidence for `RUBRIC.md` (not a learner file): part 1 of the paper item in Lean, with its
axiom list, and the contrast of part 2. Checked by `./prove check` with
`PaperEvidence.check.toml` (`expect = "pass"`).
-/
namespace PaperEvidence

/-- Part 1: a proposition with a Boolean that decides it is true or false, with no axiom. -/
theorem em_of_decision (p : Prop) (b : Bool) (hb : b = true ↔ p) : p ∨ ¬ p := by
  cases b with
  | true => exact Or.inl (hb.mp rfl)
  | false =>
    apply Or.inr
    intro hp
    have h : false = true := hb.mpr hp
    exact Bool.noConfusion h

/-- info: 'PaperEvidence.em_of_decision' does not depend on any axioms -/
#guard_msgs in
#print axioms em_of_decision

/-! Part 2.2: excluded middle for an arbitrary proposition rests on choice. -/
/-- info: 'Classical.em' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Classical.em

/-- Part 2.3: a decision for `n = 0`, from the Boolean test `n == 0`, by cases on `n` and the
distinct constructors, with no axiom (master fixer: a proof by `simp` used three). -/
theorem zero_decided : (n : Nat) → ((n == 0) = true ↔ n = 0)
  | 0 => ⟨fun _ => rfl, fun _ => rfl⟩
  | _ + 1 => ⟨fun h => Bool.noConfusion h, fun h => Nat.noConfusion h⟩

/-- Part 2.3: excluded middle for `n = 0`, from that decision, with no axiom. -/
theorem zero_or_not (n : Nat) : n = 0 ∨ ¬ n = 0 := em_of_decision (n = 0) (n == 0) (zero_decided n)

/-- info: 'PaperEvidence.zero_or_not' does not depend on any axioms -/
#guard_msgs in
#print axioms zero_or_not

end PaperEvidence
