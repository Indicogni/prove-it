-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Common
/-!
# QuotientDecide
Lesson 32-05, read the error. In the numbers modulo 5, built as a quotient, the class of 2 and the
class of 7 should be equal. A teammate applies `Quotient.sound` and asks `decide` to finish, since
both remainders are small numbers. Which goal does `decide` receive, and what does it need?
-/
namespace QuotientDecide

/-- Two naturals are related when they leave the same remainder on division by `n`. -/
def sameRem (n a b : ℕ) : Prop := a % n = b % n

/-- Having the same remainder is reflexive, symmetric and transitive. -/
theorem sameRem_equiv (n : ℕ) : Equivalence (sameRem n) :=
  ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩

/-- The relation, packaged with its proof, as a setoid on ℕ. -/
def modSetoid (n : ℕ) : Setoid ℕ := ⟨sameRem n, sameRem_equiv n⟩

theorem two_eq_seven : Quotient.mk (modSetoid 5) 2 = Quotient.mk (modSetoid 5) 7 := by
  apply Quotient.sound -- @at q1
  decide

end QuotientDecide
