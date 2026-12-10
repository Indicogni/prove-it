-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProofIrrelevance
Lesson 41-04: two proofs of the same proposition. Are they equal, and how much work does it take
to show it? Then two values of a subtype, `{n : Nat // n ≠ 0}`, with the same number and proofs
written differently.
-/
namespace ProofIrrelevance

theorem proofs_equal (p : Prop) (h₁ h₂ : p) : h₁ = h₂ := rfl

/-- info: 'ProofIrrelevance.proofs_equal' does not depend on any axioms -/
#guard_msgs in
#print axioms proofs_equal

/-- Two proofs that 3 is not 0, built in different ways. -/
theorem three_ne_zero₁ : (3 : Nat) ≠ 0 := by decide
theorem three_ne_zero₂ : (3 : Nat) ≠ 0 := Nat.succ_ne_zero 2

/-- The same number with different proofs: the same value of the subtype. -/
theorem same_value :
    (⟨3, three_ne_zero₁⟩ : {n : Nat // n ≠ 0}) = ⟨3, three_ne_zero₂⟩ := rfl

/-- info: proof_irrel {a : Prop} (h₁ h₂ : a) : h₁ = h₂ -/
#guard_msgs in
#check proof_irrel

end ProofIrrelevance
