-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoSevenFix
Read-the-state item 41-00-st. `demos/SufficesTooStrong.lean` tries this statement and fails on its
last line. Here you prove the same statement: modulo 5, the class of 2 is the class of 7.
-/
namespace TwoSevenFix

/-- Two natural numbers are related when they leave the same remainder on division by `n`. -/
def sameRem (n a b : Nat) : Prop := a % n = b % n

/-- The remainders mod `n`, as a setoid. -/
def modSetoid (n : Nat) : Setoid Nat :=
  ⟨sameRem n, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩

/-- Modulo 5, the class of 2 is the class of 7. -/
theorem two_eq_seven : Quotient.mk (modSetoid 5) 2 = Quotient.mk (modSetoid 5) 7 := by
  -- >>> GAP g1 (read-state): ask only for what an equation of classes needs.
  apply Quotient.sound
  show 2 % 5 = 7 % 5
  rfl
  -- <<< GAP g1

end TwoSevenFix
