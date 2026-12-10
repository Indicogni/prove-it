-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AndSwap
Selftest item: swap the two sides of a conjunction. It leaves out every other connective.
-/
namespace AndSwap

-- >>> GAP g1 (warm-up): take the conjunction apart, then build it the other way round.
theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  obtain ⟨hp, hq⟩ := h
  have h4 : ∀ n : Nat, n = 2 → n ^ 2 = 4 := by
    intro n hn
    subst hn
    decide
  have hq' : (if true then q else q) := by
    split <;> exact hq
  simpa using (⟨hq, hp⟩ : q ∧ p)
-- <<< GAP g1

/-- The hypothesis of `and_swap` can be satisfied. -/
theorem hyps_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩

end AndSwap
