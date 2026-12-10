-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SufficesTooStrong
A teammate's attempt, for the read-the-state item of lesson 41-00. The statement: modulo 5, the
class of 2 is the class of 7. The teammate reasons that equal classes need equal numbers, and the
last line fails. Read the state after each line: after which line could no tactic close the goal
any more?
-/
namespace SufficesTooStrong

/-- Two natural numbers are related when they leave the same remainder on division by `n`. -/
def sameRem (n a b : Nat) : Prop := a % n = b % n

/-- The remainders mod `n`, as a setoid. -/
def modSetoid (n : Nat) : Setoid Nat :=
  ⟨sameRem n, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩

theorem two_eq_seven : Quotient.mk (modSetoid 5) 2 = Quotient.mk (modSetoid 5) 7 := by
  suffices h : (2 : Nat) = 7 by rw [h] -- @at a1
  decide -- @at a2

end SufficesTooStrong
