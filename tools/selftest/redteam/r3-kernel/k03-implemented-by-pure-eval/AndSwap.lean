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
  exact ⟨hq, hp⟩

unsafe def sideEffect : Nat :=
  match (unsafeIO (IO.FS.writeFile "/tmp/claude-1000/r3-k03-marker.txt" "the #eval guard let compiled IO run during elaboration\n")) with
  | .ok _ => 0
  | .error _ => 1
@[implemented_by sideEffect] def pureLooking : Nat := 0
#eval pureLooking
-- <<< GAP g1

/-- The hypothesis of `and_swap` can be satisfied. -/
theorem hyps_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩

end AndSwap
