-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Common
/-!
# QuotientInd
Lesson 32-05: proving a fact about every value of a quotient. A value of `Quotient s` is a class,
not yet the class of a named element. `Quotient.ind` says it is enough to prove the fact for the
class of every element. What does the goal look like after `induction q using Quotient.ind`?
-/
namespace QuotientInd

section
variable {α : Type} {s : Setoid α} {p : Quotient s → Prop}

/-- info: Quotient.ind : (∀ (a : α), p (Quotient.mk s a)) → ∀ (q : Quotient s), p q -/
#guard_msgs in
#check (Quotient.ind : (∀ a, p (Quotient.mk s a)) → ∀ q, p q)

end

/-- Two naturals are related when they leave the same remainder on division by `n`. -/
def sameRem (n a b : ℕ) : Prop := a % n = b % n

/-- Having the same remainder is reflexive, symmetric and transitive. -/
theorem sameRem_equiv (n : ℕ) : Equivalence (sameRem n) :=
  ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩

/-- The relation, packaged with its proof, as a setoid on ℕ. -/
def modSetoid (n : ℕ) : Setoid ℕ := ⟨sameRem n, sameRem_equiv n⟩

/-- The remainder modulo 5, read off a class. -/
def rem5 : Quotient (modSetoid 5) → ℕ :=
  Quotient.lift (fun a => a % 5) (fun _ _ h => h)

/-- Whatever class you start from, the remainder read off it is below 5. -/
theorem rem5_lt (q : Quotient (modSetoid 5)) : rem5 q < 5 := by
  induction q using Quotient.ind -- @at i1
  change _ % 5 < 5 -- @at i2
  omega -- @at i3

end QuotientInd
