-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace DeMorgan.Hidden
open DeMorgan

/-- Witness: the hypotheses of all three laws hold at once when `p` and `q` are both false. -/
-- @lesson 05-03
theorem hyps_sat : ∃ p q : Prop, ¬(p ∨ q) ∧ (¬p ∧ ¬q) ∧ (¬p ∨ ¬q) :=
  ⟨False, False, fun h => h.elim id id, ⟨id, id⟩, Or.inl id⟩

/-- The two halves of the `∨` law compose: split, then join again. -/
-- @lesson 05-02
theorem split_then_join (p q : Prop) (h : ¬(p ∨ q)) : ¬(p ∨ q) :=
  not_or_join p q (not_or_split p q h)

/-- The laws apply at concrete propositions, not only at variables. -/
-- @lesson 05-03
theorem at_numbers (h : ¬(1 = 2 ∨ 2 = 3)) : ¬(1 = 2) :=
  (not_or_split (1 = 2) (2 = 3) h).1

end DeMorgan.Hidden
