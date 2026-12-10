-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LiftNeedsProof
Lesson 41-00: someone lifts "is it even?" to the classes mod 5 and asks `omega` for the
obligation. The obligation says: related numbers have the same parity. What does `omega` answer,
and is the obligation true?
-/
namespace LiftNeedsProof

def sameRem (n a b : Nat) : Prop := a % n = b % n

def modSetoid (n : Nat) : Setoid Nat :=
  ⟨sameRem n, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩

def parityOf : Quotient (modSetoid 5) → Nat :=
  Quotient.lift (fun a => a % 2) (fun a b h => by
    have h' : a % 5 = b % 5 := h -- @at o1
    omega)

end LiftNeedsProof
