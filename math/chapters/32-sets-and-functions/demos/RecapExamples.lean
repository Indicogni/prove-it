-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Order.Setoid.Basic
/-!
# RecapExamples
The worked examples of `CONCEPTS.md` for lessons 32-02 and 32-05, compiled. The complement of a
union, chased one element at a time; and the class of 1 equal to the class of 4 in the numbers
modulo 3. Which axioms does each one reach?
-/
namespace RecapExamples

/-- The complement of a union is the intersection of the complements. -/
theorem compl_union_eq {α : Type*} (s t : Set α) : (s ∪ t)ᶜ = sᶜ ∩ tᶜ := by
  ext x
  constructor
  · intro h
    exact ⟨fun hs => h (Or.inl hs), fun ht => h (Or.inr ht)⟩
  · rintro ⟨hs, ht⟩ (h | h)
    · exact hs h
    · exact ht h

/-- info: 'RecapExamples.compl_union_eq' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms compl_union_eq

/-- Two naturals are related when they leave the same remainder on division by `n`. -/
def sameRem (n a b : ℕ) : Prop := a % n = b % n

/-- Having the same remainder is reflexive, symmetric and transitive. -/
theorem sameRem_equiv (n : ℕ) : Equivalence (sameRem n) :=
  ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩

/-- The relation, packaged with its proof, as a setoid on ℕ. -/
def modSetoid (n : ℕ) : Setoid ℕ := ⟨sameRem n, sameRem_equiv n⟩

/-- In the numbers modulo 3, the class of 1 is the class of 4. -/
theorem one_eq_four : Quotient.mk (modSetoid 3) 1 = Quotient.mk (modSetoid 3) 4 := by
  apply Quotient.sound
  change 1 % 3 = 4 % 3
  decide

/-- info: 'RecapExamples.one_eq_four' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms one_eq_four

end RecapExamples
