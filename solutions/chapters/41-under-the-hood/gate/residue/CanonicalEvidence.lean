-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CanonicalEvidence
Maintainer evidence for the Gate 41 and twin paper rubrics (part 4), not a learner file. A function
on the classes defined through a canonical form of the pair, lifted with `Quotient.lift`, stays
within `propext` and `Quot.sound`; one that picks an arbitrary member with `Classical.choose` reaches
`Classical.choice`. The relation is the gate's reference `IntRel`.
-/
namespace CanonicalEvidence

def IntRel (x y : Nat × Nat) : Prop := x.1 + y.2 = y.1 + x.2

def intSetoid : Setoid (Nat × Nat) :=
  ⟨IntRel, ⟨fun _ => by unfold IntRel; omega,
    fun h => by unfold IntRel at *; omega,
    fun h₁ h₂ => by unfold IntRel at *; omega⟩⟩

/-- The canonical form of a pair: the same integer, with a 0 on one side. -/
def canon (x : Nat × Nat) : Nat × Nat := (x.1 - x.2, x.2 - x.1)

/-- Related pairs have the same canonical form. -/
theorem canon_respects (a b : Nat × Nat) (h : IntRel a b) : canon a = canon b := by
  unfold IntRel at h
  unfold canon
  have h1 : a.1 - a.2 = b.1 - b.2 := by omega
  have h2 : a.2 - a.1 = b.2 - b.1 := by omega
  rw [h1, h2]

/-- The canonical form of an integer, read off its class with no choice. -/
def canonOf : Quotient intSetoid → Nat × Nat :=
  Quotient.lift canon canon_respects

/-- info: (0, 3) -/
#guard_msgs in
#eval canonOf (Quotient.mk intSetoid (2, 5))

/-- info: 'CanonicalEvidence.canonOf' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms canonOf

/-- An arbitrary member of the class, picked by choice. -/
noncomputable def someMember (x : Quotient intSetoid) : Nat × Nat :=
  Classical.choose (Quotient.exists_rep x)

/-- info: 'CanonicalEvidence.someMember' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms someMember

/-- The canonical form of a duration: minutes below 60. -/
def canonDur (x : Nat × Nat) : Nat × Nat := (x.1 + x.2 / 60, x.2 % 60)

/-- Related durations have the same canonical form. -/
theorem canonDur_respects (a b : Nat × Nat) (h : 60 * a.1 + a.2 = 60 * b.1 + b.2) :
    canonDur a = canonDur b := by
  unfold canonDur
  have h1 : a.1 + a.2 / 60 = b.1 + b.2 / 60 := by omega
  have h2 : a.2 % 60 = b.2 % 60 := by omega
  rw [h1, h2]

/-- info: 'CanonicalEvidence.canonDur_respects' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms canonDur_respects

end CanonicalEvidence
