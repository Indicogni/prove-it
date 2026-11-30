-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FromNothing
Warm-up for lesson 05-05: proofs whose hypotheses can never all hold. The first theorem is worked
for you; the other two are yours. Each statement is true, and none of them tells you anything
about `q`: that is what vacuous truth looks like from the inside.
-/
namespace FromNothing

/-- Worked: from a proof of `False`, any proposition `q` follows. -/
theorem false_implies (q : Prop) : False → q := by
  intro h -- @safe
  exact False.elim h -- @safe

/-- `hp` and `hnp` contradict each other, so even a goal that can never be true is provable. -/
theorem from_clash (p q : Prop) (hp : p) (hnp : ¬p) : q ∧ ¬q := by
  exfalso
  -- >>> GAP g1 (warm-up): the goal is now False, and two hypotheses clash; combine them.
  exact hnp hp
  -- <<< GAP g1

-- >>> GAP g2 (warm-up): one half of h is a proof of False; take it out and use it.
theorem from_false_pair (p q : Prop) (h : p ∧ False) : q := by
  obtain ⟨_, hFalse⟩ := h
  exact False.elim hFalse
-- <<< GAP g2

end FromNothing
