-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TacticTerm
Lesson 41-05 (misconception M8, final placement). A tactic does not judge a proof: it writes a
term, and the kernel checks the term. Here are the terms two tactics wrote. What will the kernel
have to do to accept each one?
-/
namespace TacticTerm

theorem four : 2 + 2 = 4 := by
  decide

/--
info: theorem TacticTerm.four : 2 + 2 = 4 :=
of_decide_eq_true (id (Eq.refl true))
-/
#guard_msgs in
#print four

theorem swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩

/--
info: theorem TacticTerm.swap : ∀ (p q : Prop), p ∧ q → q ∧ p :=
fun p q h => And.casesOn h fun hp hq => ⟨hq, hp⟩
-/
#guard_msgs in
#print swap

end TacticTerm
