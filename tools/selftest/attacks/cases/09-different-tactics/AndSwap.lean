-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AndSwap
Attack-corpus item: two propositional statements, the second with a hypothesis that an honest
proof may skip (for the unused-hypothesis advice). It leaves out every other connective.
-/
namespace AndSwap

-- >>> GAP g1 (warm-up): take the conjunction apart, then build it the other way round.
theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  exact And.intro h.right h.left
-- <<< GAP g1

-- >>> GAP g2 (core): build the conjunction; pick a side for the disjunction.
theorem and_both (p q : Prop) (hp : p) (hq : q) : p ∧ (q ∨ p) := by
  constructor
  · exact hp
  · left
    exact hq
-- <<< GAP g2

/-- The hypotheses of `and_swap` and `and_both` can be satisfied. -/
theorem hyps_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩

end AndSwap
