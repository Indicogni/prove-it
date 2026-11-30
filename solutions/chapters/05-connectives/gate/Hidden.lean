-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace DeMorgan.Hidden
open DeMorgan

/-- Witness: the hypotheses of laws 1, 2, 4 and 5 hold at once when `p` and `q` are both
`False`, so none of the laws is true only because its hypothesis can never hold. -/
-- @lesson 05-03
theorem hyps_sat : ¬(False ∨ False) ∧ (¬False ∧ ¬False) ∧ (¬False ∨ ¬False) ∧ ¬(False ∧ False) :=
  ⟨fun h => h.elim id id, ⟨id, id⟩, Or.inl id, fun h => h.1⟩

/-- The two halves of law 3 compose: split, then join again. -/
-- @lesson 05-02
theorem split_then_join (p q : Prop) (h : ¬(p ∨ q)) : ¬(p ∨ q) :=
  not_or_join p q (not_or_split p q h)

/-- Law 1 applies at concrete propositions about numbers, not only at variables. -/
-- @lesson 05-03
theorem at_numbers (h : ¬(2 ∣ 3 ∨ 2 ∣ 5)) : ¬ 2 ∣ 3 :=
  (not_or_split _ _ h).1

/-- Law 5 applies at concrete propositions about numbers. -/
-- @lesson 05-06
theorem classical_at_numbers (h : ¬(2 ∣ 9 ∧ 3 ∣ 9)) : ¬ 2 ∣ 9 ∨ ¬ 3 ∣ 9 :=
  not_or_not_of_not_and _ _ h

end DeMorgan.Hidden
