-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PerTheorem
Selftest item for the per-theorem keys of `check.toml`: `axioms_by_name` (one law must be
constructive, the other may be classical), the `hypotheses` table (one theorem keeps a hypothesis
unused on purpose) and `witness_applies` (the witness the learner writes must apply the law).
-/
namespace PerTheorem

-- >>> GAP g1 (core): refute each side of the disjunction, with no classical step.
theorem not_or_split (p q : Prop) (h : ¬(p ∨ q)) : ¬p ∧ ¬q := by -- @gate-leak-ok reason=planted: the item reuses its gate law
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)
-- <<< GAP g1

-- >>> GAP g2 (core): this law may use excluded middle.
theorem em_here (p : Prop) : p ∨ ¬p := by -- @gate-leak-ok reason=planted: the item reuses the twin gate law
  exact Classical.em p
-- <<< GAP g2

-- >>> GAP g3 (core): `extra` stays unused; it is the evidence of the exercise.
theorem keeps_extra (p q : Prop) (extra : q) (hp : p) : p := by
  exact hp
-- <<< GAP g3

-- >>> GAP g4 (core): show that the hypothesis of `not_or_split` can hold, by applying it.
theorem split_witness : ¬False ∧ ¬False := by
  apply not_or_split False False
  intro h
  rcases h with h | h
  · exact h
  · exact trivial
-- <<< GAP g4

end PerTheorem
