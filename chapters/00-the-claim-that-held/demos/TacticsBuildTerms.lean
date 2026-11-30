-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# TacticsBuildTerms
Lesson 00-04, `:::deeper` only: the three tactic lines of lesson 00-03's proof check as they
go, but those checks are not the ones Lean trusts. They build a term, the value `#print` shows,
and the kernel re-checks that term on its own. `#print axioms` lists the axioms the term relies
on. Read-only.
-/
namespace TacticsBuildTerms

theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  intro h
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩

/--
info: theorem TacticsBuildTerms.and_swap : ∀ (p q : Prop), p ∧ q → q ∧ p :=
fun p q h => And.casesOn h fun hp hq => ⟨hq, hp⟩
-/
#guard_msgs in
#print and_swap

/-- info: 'TacticsBuildTerms.and_swap' does not depend on any axioms -/
#guard_msgs in
#print axioms and_swap

end TacticsBuildTerms
