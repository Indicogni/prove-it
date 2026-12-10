-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DiaconescuStep
Stretch 41-03-ex3. Diaconescu's argument in two pieces: first, when `p` holds, the element choice
picks for "is `True`, or `p`" equals the one it picks for "is `False`, or `p`"; then excluded
middle from that. The supplied lemmas set up the two predicates and what choice promises about
each pick. Which axiom does each of your two proofs need, and where?
-/
namespace DiaconescuStep

/-- Some proposition is `True`, or else `p` holds. -/
theorem existsU (p : Prop) : ∃ x : Prop, x = True ∨ p := ⟨True, Or.inl rfl⟩

/-- Some proposition is `False`, or else `p` holds. -/
theorem existsV (p : Prop) : ∃ x : Prop, x = False ∨ p := ⟨False, Or.inl rfl⟩

/-- What choice promises about its pick for the first predicate. -/
theorem pickU_spec (p : Prop) : Classical.choose (existsU p) = True ∨ p :=
  Classical.choose_spec (existsU p)

/-- What choice promises about its pick for the second predicate. -/
theorem pickV_spec (p : Prop) : Classical.choose (existsV p) = False ∨ p :=
  Classical.choose_spec (existsV p)

/-- Choice sees only the predicate: equal predicates get equal picks. -/
theorem pick_congr (P Q : Prop → Prop) (hPQ : P = Q) (hP : ∃ x, P x) (hQ : ∃ x, Q x) :
    Classical.choose hP = Classical.choose hQ := by
  cases hPQ
  rfl

-- >>> GAP helpers (stretch): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- When `p` holds, the two picks are the same proposition. -/
theorem picks_agree (p : Prop) (hp : p) :
    Classical.choose (existsU p) = Classical.choose (existsV p) := by
  -- >>> GAP g1 (stretch): when `p` holds, the two picks agree.
  apply pick_congr
  funext x
  apply propext
  constructor
  · intro _
    exact Or.inr hp
  · intro _
    exact Or.inr hp
  -- <<< GAP g1

/-- Excluded middle, from the two picks. -/
theorem em'' (p : Prop) : p ∨ ¬p := by
  -- >>> GAP g2 (stretch): excluded middle, from the two picks.
  have _shortcut := @Classical.not_forall Nat (fun n => n = n)
  rcases pickU_spec p with hu | hp
  · rcases pickV_spec p with hv | hp
    · right
      intro hp
      have h := picks_agree p hp
      rw [hu, hv] at h
      rw [← h]
      trivial
    · left
      exact hp
  · left
    exact hp
  -- <<< GAP g2

/-- Witness: `picks_agree` for a proposition that holds. -/
theorem picks_agree_witness :
    Classical.choose (existsU (1 = 1)) = Classical.choose (existsV (1 = 1)) :=
  picks_agree (1 = 1) rfl

end DiaconescuStep
