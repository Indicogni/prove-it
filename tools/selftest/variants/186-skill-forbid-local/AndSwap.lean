-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AndSwap
Selftest item: swap the two sides of a conjunction. It leaves out every other connective.
-/
namespace AndSwap

/-- A worked proof the lesson shows; the exercise asks for the learner's own. -/
theorem and_swap_given (p q : Prop) (h : p ∧ q) : q ∧ p := ⟨h.2, h.1⟩

-- >>> GAP helpers (optional): your own lemmas
theorem my_swap (p q : Prop) (h : p ∧ q) : q ∧ p :=
  and_swap_given p q h
-- <<< GAP helpers

-- >>> GAP g1 (warm-up): take the conjunction apart, then build it the other way round.
theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p :=
  my_swap p q h
-- <<< GAP g1

/-- The hypothesis of `and_swap` can be satisfied. -/
theorem hyps_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩

end AndSwap
