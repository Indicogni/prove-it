-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ChoiceGivesEm
Lesson 41-03's worked proof: excluded middle from choice, the way Diaconescu argued it. Two
predicates on propositions, "is `True`, or `p`" and "is `False`, or `p`", each hold of something,
so choice picks an element for each. Step through it and, at each step, ask which of the three
axioms the step brings in, if any.
-/
namespace ChoiceGivesEm

/-- Choice looks only at the predicate: equal predicates get equal picks. -/
theorem choose_congr {α : Type} (P Q : α → Prop) (hPQ : P = Q) (hP : ∃ x, P x)
    (hQ : ∃ x, Q x) : Classical.choose hP = Classical.choose hQ := by
  cases hPQ
  rfl

/-- Excluded middle, for any proposition `p`. -/
theorem em' (p : Prop) : p ∨ ¬p := by
  have exU : ∃ x : Prop, x = True ∨ p := ⟨True, Or.inl rfl⟩ -- @at e1
  have exV : ∃ x : Prop, x = False ∨ p := ⟨False, Or.inl rfl⟩ -- @at e2
  have hu : Classical.choose exU = True ∨ p := Classical.choose_spec exU -- @at c1
  have hv : Classical.choose exV = False ∨ p := Classical.choose_spec exV -- @at c2
  have same : p → Classical.choose exU = Classical.choose exV := by -- @at m1
    intro hp -- @at m2
    apply choose_congr -- @at m3
    funext x -- @at f1
    apply propext -- @at p1
    constructor -- @at p2
    · intro _ -- @at p3
      exact Or.inr hp -- @at p4
    · intro _ -- @at p5
      exact Or.inr hp -- @at p6
  rcases hu with hu | hp -- @at k1
  · rcases hv with hv | hp -- @at k2
    · right -- @at k3
      intro hp -- @at k4
      have h := same hp -- @at k5
      rw [hu, hv] at h -- @at k6
      rw [← h] -- @at k7
      trivial -- @at k8
    · left -- @at k9
      exact hp -- @at k10
  · left -- @at k11
    exact hp -- @at k12

end ChoiceGivesEm
