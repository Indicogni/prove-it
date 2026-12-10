-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Diaconescu
Lesson 41-03: why excluded middle needs choice. Diaconescu's argument, written out in Lean. Two
predicates on propositions, `U` ("is `True`, or `p`") and `V` ("is `False`, or `p`"), each hold
of something, so `Classical.choose` picks a witness for each. If `p` holds, `U` and `V` are the
same predicate, so the two picks are equal. Where does each of the three axioms enter? Read the
axiom lists at the end.
-/
namespace Diaconescu

/-- `Classical.choose` looks only at the predicate: equal predicates give equal picks. -/
theorem choose_congr {α : Type} (P Q : α → Prop) (hPQ : P = Q) (hP : ∃ x, P x)
    (hQ : ∃ x, Q x) : Classical.choose hP = Classical.choose hQ := by
  cases hPQ
  rfl

/-- Excluded middle, from choice, function extensionality and propositional extensionality. -/
theorem em' (p : Prop) : p ∨ ¬p := by
  have exU : ∃ x : Prop, x = True ∨ p := ⟨True, Or.inl rfl⟩
  have exV : ∃ x : Prop, x = False ∨ p := ⟨False, Or.inl rfl⟩
  have hu : Classical.choose exU = True ∨ p := Classical.choose_spec exU
  have hv : Classical.choose exV = False ∨ p := Classical.choose_spec exV
  have same : p → Classical.choose exU = Classical.choose exV := by
    intro hp
    apply choose_congr
    funext x
    apply propext
    constructor
    · intro _
      exact Or.inr hp
    · intro _
      exact Or.inr hp
  rcases hu with hu | hp
  · rcases hv with hv | hp
    · right
      intro hp
      have h := same hp
      rw [hu, hv] at h
      rw [← h]
      trivial
    · left
      exact hp
  · left
    exact hp

/-- info: 'Diaconescu.choose_congr' depends on axioms: [Classical.choice] -/
#guard_msgs in
#print axioms choose_congr

/-- info: 'Diaconescu.em'' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms em'

/-- info: Classical.choose.{u} {α : Sort u} {p : α → Prop} (h : ∃ x, p x) : α -/
#guard_msgs in
#check Classical.choose

/-- info: Classical.choose_spec.{u} {α : Sort u} {p : α → Prop} (h : ∃ x, p x) : p (Classical.choose h) -/
#guard_msgs in
#check Classical.choose_spec

end Diaconescu
