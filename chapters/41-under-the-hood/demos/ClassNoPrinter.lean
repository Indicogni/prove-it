-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClassNoPrinter
Lesson 41-00's error. `remOf` prints the remainder a class stands for. What happens when you ask
`#eval` to print the class itself?
-/
namespace ClassNoPrinter

def sameRem (n a b : Nat) : Prop := a % n = b % n

def modSetoid (n : Nat) : Setoid Nat :=
  ⟨sameRem n, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩

#eval Quotient.mk (modSetoid 5) 7

end ClassNoPrinter
